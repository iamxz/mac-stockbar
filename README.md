# StockBar

macOS 菜单栏股票实时监控工具

## 功能

- 实时显示股票价格和涨跌幅
- 10秒自动刷新
- 支持配置自定义股票代码

## 使用

1. 构建：
```bash
./build_swift.sh
```

2. 配置股票代码（可选）：
创建 `config.json`：
```json
{
  "stock_code": "sh513330"
}
```

3. 运行：
```bash
./StockBar
```

## 股票代码格式

- 上海：`sh` + 代码（如 `sh513330`）
- 深圳：`sz` + 代码（如 `sz000001`）

## 打包

```bash
./package.sh
```
