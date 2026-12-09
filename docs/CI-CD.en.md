# CI/CD Guide

This repository uses GitHub Actions for continuous integration and release automation. All jobs run on the `macos-latest` (Apple Silicon) runner. No extra secrets are required; releases use the built-in `GITHUB_TOKEN`.

## Workflows

| Workflow | File | Trigger | Purpose |
| --- | --- | --- | --- |
| CI | `.github/workflows/ci.yml` | Pull requests, pushes to `main`, manual dispatch | Builds the universal binary and verifies `.app`, `Info.plist` and DMG |
| Release | `.github/workflows/release.yml` | Pushing `v*` tags | Builds and publishes DMG, ZIP and SHA256 checksums to GitHub Releases |

New commits on the same branch cancel in-flight CI runs (`concurrency`); release runs are never auto-cancelled.

## CI workflow

Steps:

1. Check out the code and print `swiftc --version`;
2. Run `VERSION=0.0.0-ci UNIVERSAL=1 ./scripts/build.sh`, compiling arm64 and x86_64 binaries and merging them with `lipo`;
3. Verify with `lipo -info` (architectures), `plutil -lint` (`Info.plist`) and `hdiutil verify` (DMG);
4. Upload the DMG and a zipped `.app` as build artifacts, kept for 90 days.

CI only compiles and validates packaging — it never launches the app or publishes anything.

## Release workflow

### Publishing a version

```bash
# 1. Make sure main is up to date and CI is green
git tag v1.2.0
git push origin v1.2.0
```

Pushing the tag triggers:

1. Tag format validation: must be `vMAJOR.MINOR.PATCH` (e.g. `v1.2.0`), otherwise the job fails;
2. Build with the version from the tag: `VERSION=1.2.0 UNIVERSAL=1 ./scripts/build.sh`;
3. Generate `StockBar-1.2.0.dmg`, `StockBar-1.2.0-macOS-universal.zip` and `SHA256SUMS.txt`;
4. Create the GitHub Release via `gh release create` and upload the files.

### Versioning conventions

- Once pushed, a tag is an archive: **never move or overwrite a published tag**. Ship a new patch version (e.g. `v1.2.1`) for fixes.
- The version is written into `Info.plist` as `CFBundleVersion` / `CFBundleShortVersionString`.
- To withdraw a release, delete it with `gh release delete <tag>` (or via the web UI), then delete the tag and re-release.

## Build artifacts

- **Universal binary**: compiled with `-target arm64-apple-macos11.0` and `-target x86_64-apple-macos10.13`, then combined with `lipo`. Minimum supported OS is macOS 11.0.
- **Ad-hoc signing**: the `.app` is signed with `codesign --sign -`. `lipo` invalidates signatures, so the packaging script re-signs after merging — otherwise the app cannot launch on Apple Silicon.
- **Not notarized**: on first launch, right-click the app and choose **Open**, or run `xattr -dr com.apple.quarantine /Applications/StockBar.app`.

## Local equivalents

```bash
# Same as CI: universal build + verification
VERSION=0.0.0-ci UNIVERSAL=1 ./scripts/build.sh
lipo -info build/StockBar.app/Contents/MacOS/StockBar
hdiutil verify build/StockBar-0.0.0-ci.dmg
```

## Permissions and secrets

- Workflows only use the repository's `GITHUB_TOKEN`: read-only for CI, `contents: write` for Release.
- Adding Apple Developer ID signing and notarization later would require certificate and App Store Connect API key secrets and a signed packaging flow; this is not implemented yet.

## Troubleshooting

- **App won't open / "damaged" warning**: expected for a non-notarized app; see the Gatekeeper note above.
- **Release fails with an invalid tag**: tags must look like `v1.2.0`, not `1.2.0` or `v1.2`.
- **Re-running a release**: re-run the failed workflow from the Actions tab, or delete the existing release and re-push the same tag (do not move published tags).
- **Runner changes**: `macos-latest` tracks GitHub's OS upgrades; pin a specific image (e.g. `macos-14`) if you need a stable environment.
