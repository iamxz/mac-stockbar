# StockBar

[![CI](https://github.com/iamxz/mac-stockbar/actions/workflows/ci.yml/badge.svg)](https://github.com/iamxz/mac-stockbar/actions/workflows/ci.yml)

macOS 菜单栏股票实时监控工具 · [English](README.en.md)

## 功能

- 菜单栏实时显示多只股票的价格与涨跌幅
- 第一只股票显示在状态栏，右键查看全部
- 点击状态栏打开管理窗口，支持添加、删除、拖拽排序
- 每 10 秒自动刷新

## 安装

1. 从 [Releases](https://github.com/iamxz/mac-stockbar/releases) 下载最新的 `StockBar-x.y.z.dmg`
2. 打开 DMG，将 `StockBar.app` 拖入「应用程序」文件夹
3. 首次打开需右键点击应用，选择「打开」

## 使用

- **左键点击**状态栏：打开管理窗口，添加、删除或拖拽排序股票
- **右键点击**状态栏：查看所有股票
- **退出**：`Cmd+Q`
- 股票代码格式：上海 `sh` + 代码（如 `sh513330`），深圳 `sz` + 代码（如 `sz000001`）
- 股票列表保存在 `~/.stockbar/config.json`，由应用自动管理

## 本地构建

```bash
./scripts/build.sh
```

构建细节与 CI/CD 说明见 [docs/CI-CD.md](docs/CI-CD.md)。
