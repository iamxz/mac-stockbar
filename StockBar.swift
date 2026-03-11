import Cocoa

class StockBar: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var timer: Timer?
    var stockCode = "sh513330"
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "📈 Loading..."
        
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q"))
        statusItem.menu = menu
        
        loadConfig()
        updateStock()
        timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { _ in self.updateStock() }
    }
    
    @objc func quit() {
        NSApplication.shared.terminate(nil)
    }
    
    func loadConfig() {
        if let data = try? Data(contentsOf: URL(fileURLWithPath: "config.json")),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: String],
           let code = json["stock_code"] { stockCode = code }
    }
    
    func updateStock() {
        guard let url = URL(string: "https://qt.gtimg.cn/q=\(stockCode)") else { return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data,
                  let text = String(data: data, encoding: .init(rawValue: CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)))),
                  let parts = text.split(separator: "~").map(String.init) as [String]?,
                  parts.count >= 33,
                  let price = Double(parts[3]),
                  let change = Double(parts[31]),
                  let percent = Double(parts[32]) else {
                DispatchQueue.main.async { self.statusItem.button?.title = "⚠️ 数据获取失败" }
                return
            }
            let icon = change > 0 ? "🔴" : change < 0 ? "🟢" : "⚪"
            let sign = change > 0 ? "+" : ""
            DispatchQueue.main.async {
                self.statusItem.button?.title = String(format: "%@ %.3f (%@%.3f%%)", icon, price, sign, percent)
            }
        }.resume()
    }
}

let app = NSApplication.shared
let delegate = StockBar()
app.delegate = delegate
app.run()
