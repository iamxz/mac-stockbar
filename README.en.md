# StockBar

[![CI](https://github.com/iamxz/mac-stockbar/actions/workflows/ci.yml/badge.svg)](https://github.com/iamxz/mac-stockbar/actions/workflows/ci.yml)

Real-time stock watcher for the macOS menu bar · [中文](README.md)

## Features

- Live price and change percentage for multiple stocks in the menu bar
- The first stock is shown in the menu bar; right-click to see all
- Click the menu bar item to open the management window (add, remove, drag to reorder)
- Auto-refreshes every 10 seconds

## Install

1. Download the latest `StockBar-x.y.z.dmg` from [Releases](https://github.com/iamxz/mac-stockbar/releases)
2. Open the DMG and drag `StockBar.app` into Applications
3. On first launch, right-click the app and choose **Open**

## Usage

- **Left click** the menu bar item: open the management window to add, remove or reorder stocks
- **Right click** the menu bar item: list all stocks
- **Quit**: `Cmd+Q`
- Stock codes: Shanghai `sh` + code (e.g. `sh513330`), Shenzhen `sz` + code (e.g. `sz000001`)
- The stock list is stored in `~/.stockbar/config.json` and managed by the app

## Local build

```bash
./scripts/build.sh
```

See [docs/CI-CD.en.md](docs/CI-CD.en.md) for build details and CI/CD.
