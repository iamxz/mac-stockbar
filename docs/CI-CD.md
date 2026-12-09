# CI/CD 说明

本仓库使用 GitHub Actions 完成持续集成与发布，全部运行在 `macos-latest`（Apple Silicon）runner 上。无需额外密钥，发布使用内置的 `GITHUB_TOKEN`。

## 工作流一览

| 工作流 | 文件 | 触发条件 | 作用 |
| --- | --- | --- | --- |
| CI | `.github/workflows/ci.yml` | PR、推送到 `main`、手动触发 | 构建通用二进制，校验 `.app`、`Info.plist` 与 DMG |
| Release | `.github/workflows/release.yml` | 推送 `v*` tag | 构建并发布 DMG、ZIP、SHA256 校验和到 GitHub Releases |

同一分支的新提交会取消仍在运行中的旧 CI（`concurrency`）；发布任务不会自动取消。

## CI 工作流

步骤：

1. 检出代码，打印 `swiftc --version`；
2. 执行 `VERSION=0.0.0-ci UNIVERSAL=1 ./scripts/build.sh`，编译 arm64 与 x86_64 两份二进制并用 `lipo` 合并；
3. `lipo -info` 检查架构、`plutil -lint` 检查 `Info.plist`、`hdiutil verify` 检查 DMG；
4. 将 DMG 与 `.app` 的 zip 作为构建产物上传，保留 90 天。

CI 只做编译与打包校验，不运行应用、不发布。

## Release 工作流

### 发版步骤

```bash
# 1. 确保 main 是最新的且 CI 通过
git tag v1.2.0
git push origin v1.2.0
```

推送 tag 后自动执行：

1. 校验 tag 格式必须为 `vMAJOR.MINOR.PATCH`（如 `v1.2.0`），否则直接失败；
2. 以 tag 去掉 `v` 后的版本号构建：`VERSION=1.2.0 UNIVERSAL=1 ./scripts/build.sh`；
3. 生成 `StockBar-1.2.0.dmg`、`StockBar-1.2.0-macOS-universal.zip` 与 `SHA256SUMS.txt`；
4. 通过 `gh release create` 创建 GitHub Release 并上传上述文件。

### 版本管理约定

- tag 一经推送即视为档案，**不要移动或覆盖已发布 tag**；需要修复时发布新的补丁版本（如 `v1.2.1`）。
- 版本号会写入 `Info.plist` 的 `CFBundleVersion` / `CFBundleShortVersionString`。
- 如需撤下某个 Release，先 `gh release delete <tag>`（或网页删除），再删除对应 tag 并重新发版。

## 构建产物说明

- **通用二进制**：分别以 `-target arm64-apple-macos11.0` 与 `-target x86_64-apple-macos10.13` 编译后 `lipo` 合并，最低支持 macOS 11.0。
- **临时签名（ad-hoc）**：`.app` 使用 `codesign --sign -` 签名。`lipo` 合并会使原签名失效，因此打包脚本合并后会重新签名，否则 Apple Silicon 上无法启动。
- **未公证**：首次打开需右键 → 打开，或执行 `xattr -dr com.apple.quarantine /Applications/StockBar.app`。

## 本地等价命令

```bash
# CI 等价：通用构建 + 校验
VERSION=0.0.0-ci UNIVERSAL=1 ./scripts/build.sh
lipo -info build/StockBar.app/Contents/MacOS/StockBar
hdiutil verify build/StockBar-0.0.0-ci.dmg
```

## 权限与密钥

- 工作流仅使用仓库自带的 `GITHUB_TOKEN`：CI 为只读，Release 需要 `contents: write`。
- 如后续要加入 Apple Developer ID 签名与公证，需要新增证书、App Store Connect API Key 等 secrets，并更换为带签名的打包流程；当前未实现。

## 常见问题

- **应用打不开 / 提示「已损坏」**：未公证导致，见上方 Gatekeeper 说明。
- **Release 失败提示 tag 无效**：tag 必须形如 `v1.2.0`，不能是 `1.2.0` 或 `v1.2`。
- **重新运行发布**：在 Actions 页面重跑失败的 run，或删除已存在的 Release 后重新推送同名 tag（不建议移动已发布 tag）。
- **runner 变化**：`macos-latest` 会随 GitHub 升级系统；如需固定环境可改为具体版本（如 `macos-14`）。
