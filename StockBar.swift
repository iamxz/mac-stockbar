import Cocoa

struct Stock: Codable {
    var code: String
    var name: String = ""
    var price: Double = 0
    var change: Double = 0
    var percent: Double = 0
}

class StockBar: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var timer: Timer?
    var stocks: [Stock] = []
    var manageWindow: ManageWindow?
    var upImage: NSImage?
    var downImage: NSImage?
    var flatImage: NSImage?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupAppMenu()
        
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "📈 Loading..."
        
        loadIcons()
        setupClickAction()
        
        loadConfig()
        updateStock()
        timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { _ in self.updateStock() }
    }
    
    func setupAppMenu() {
        let mainMenu = NSMenu()
        
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        
        let appMenu = NSMenu()
        appMenu.addItem(NSMenuItem(title: "退出 StockBar", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        
        appMenuItem.submenu = appMenu
        
        let editMenuItem = NSMenuItem(title: "编辑", action: nil, keyEquivalent: "")
        mainMenu.addItem(editMenuItem)
        
        let editMenu = NSMenu(title: "编辑")
        editMenu.addItem(NSMenuItem(title: "剪切", action: #selector(NSText.cut(_:)), keyEquivalent: "x"))
        editMenu.addItem(NSMenuItem(title: "复制", action: #selector(NSText.copy(_:)), keyEquivalent: "c"))
        editMenu.addItem(NSMenuItem(title: "粘贴", action: #selector(NSText.paste(_:)), keyEquivalent: "v"))
        editMenu.addItem(NSMenuItem(title: "全选", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a"))
        
        editMenuItem.submenu = editMenu
        
        NSApp.mainMenu = mainMenu
    }
    
    func loadIcons() {
        let bundle = Bundle.main.resourcePath ?? FileManager.default.currentDirectoryPath
        if let upImg = NSImage(contentsOfFile: "\(bundle)/icons/up.png") {
            upImg.size = NSSize(width: 16, height: 16)
            upImage = upImg
        }
        if let downImg = NSImage(contentsOfFile: "\(bundle)/icons/down.png") {
            downImg.size = NSSize(width: 16, height: 16)
            downImage = downImg
        }
    }
    
    func setupMenu() {
        statusItem.menu = NSMenu()
    }
    
    func setupClickAction() {
        statusItem.button?.target = self
        statusItem.button?.action = #selector(statusItemClicked)
        statusItem.button?.sendAction(on: [.rightMouseDown])
        
        NSEvent.addLocalMonitorForEvents(matching: .rightMouseDown) { [weak self] event in
            guard let self = self,
                  let button = self.statusItem.button,
                  button.frame.contains(event.locationInWindow) else {
                return event
            }
            self.statusItemClicked()
            return nil
        }
    }
    
    @objc func statusItemClicked() {
        if manageWindow == nil {
            manageWindow = ManageWindow(stockBar: self)
        }
        manageWindow?.showWindow()
    }
    
    func updateMenu() {
        if stocks.count <= 1 {
            statusItem.menu = nil
            return
        }
        
        let menu = NSMenu()
        for stock in stocks {
            let item = NSMenuItem()
            let sign = stock.percent > 0 ? "+" : ""
            item.title = String(format: "%@ %.3f (%@%.2f%%)", stock.name, stock.price, sign, stock.percent)
            
            if stock.percent > 0, let img = upImage {
                let icon = img.copy() as! NSImage
                icon.size = NSSize(width: 16, height: 16)
                item.image = icon
            } else if stock.percent < 0, let img = downImage {
                let icon = img.copy() as! NSImage
                icon.size = NSSize(width: 16, height: 16)
                item.image = icon
            }
            
            menu.addItem(item)
        }
        statusItem.menu = menu
    }
    
    func loadConfig() {
        let configPath = getConfigPath()
        if let data = try? Data(contentsOf: URL(fileURLWithPath: configPath)),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let codes = json["stock_codes"] as? [String] {
            stocks = codes.map { Stock(code: $0) }
        } else {
            stocks = [Stock(code: "sh513330")]
        }
    }
    
    func saveConfig() {
        let json = ["stock_codes": stocks.map { $0.code }]
        if let data = try? JSONSerialization.data(withJSONObject: json, options: .prettyPrinted) {
            let configPath = getConfigPath()
            try? data.write(to: URL(fileURLWithPath: configPath))
        }
    }
    
    func getConfigPath() -> String {
        let homeDir = FileManager.default.homeDirectoryForCurrentUser.path
        let configDir = "\(homeDir)/.stockbar"
        try? FileManager.default.createDirectory(atPath: configDir, withIntermediateDirectories: true)
        return "\(configDir)/config.json"
    }
    
    func updateStock() {
        let group = DispatchGroup()
        var updatedStocks: [Stock] = stocks
        
        for i in 0..<updatedStocks.count {
            group.enter()
            let code = updatedStocks[i].code
            guard let url = URL(string: "https://qt.gtimg.cn/q=\(code)") else {
                group.leave()
                continue
            }
            
            URLSession.shared.dataTask(with: url) { data, _, _ in
                defer { group.leave() }
                guard let data = data,
                      let text = String(data: data, encoding: .init(rawValue: CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)))),
                      let parts = text.split(separator: "~").map(String.init) as [String]?,
                      parts.count >= 6,
                      let current = Double(parts[3]),
                      let prevClose = Double(parts[4]) else { return }
                
                let change = current - prevClose
                let percent = prevClose > 0 ? (change / prevClose * 100) : 0
                
                updatedStocks[i].name = parts[1]
                updatedStocks[i].price = current
                updatedStocks[i].change = change
                updatedStocks[i].percent = percent
            }.resume()
        }
        
        group.notify(queue: .main) {
            self.stocks = updatedStocks
            self.updateStatusBar()
            self.updateMenu()
            self.manageWindow?.tableView.reloadData()
        }
    }
    
    func fetchStock(at index: Int, completion: @escaping () -> Void) {
        completion()
    }
    
    func updateStatusBar() {
        guard !stocks.isEmpty else {
            statusItem.button?.title = "⚠️ 无股票"
            statusItem.button?.image = nil
            return
        }
        let stock = stocks[0]
        let sign = stock.percent > 0 ? "+" : ""
        statusItem.button?.title = String(format: "%.3f (%@%.2f%%)", stock.price, sign, stock.percent)
        
        if stock.percent > 0, let img = upImage {
            statusItem.button?.image = img
        } else if stock.percent < 0, let img = downImage {
            statusItem.button?.image = img
        } else {
            statusItem.button?.image = nil
        }
        statusItem.button?.imagePosition = .imageLeading
    }
}

class ManageWindow: NSWindow, NSTableViewDataSource, NSTableViewDelegate, NSWindowDelegate, NSTextFieldDelegate {
    weak var stockBar: StockBar!
    var tableView: NSTableView!
    var inputField: NSTextField!
    
    init(stockBar: StockBar) {
        self.stockBar = stockBar
        super.init(contentRect: NSRect(x: 0, y: 0, width: 320, height: 450), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        title = "股票管理"
        delegate = self
        level = .floating
        setupUI()
        center()
    }
    
    func setupUI() {
        let container = NSView(frame: contentView!.bounds)
        
        inputField = NSTextField(frame: NSRect(x: 20, y: 400, width: 200, height: 30))
        inputField.placeholderString = "请输入沪深股票代码"
        inputField.delegate = self
        inputField.lineBreakMode = .byClipping
        inputField.usesSingleLineMode = true
        inputField.maximumNumberOfLines = 1
        inputField.formatter = MaxLengthFormatter(maxLength: 10)
        inputField.wantsLayer = true
        inputField.layer?.cornerRadius = 4
        inputField.layer?.borderWidth = 1
        inputField.layer?.borderColor = NSColor.lightGray.cgColor
        inputField.focusRingType = .none
        container.addSubview(inputField)
        
        let addButton = NSButton(frame: NSRect(x: 230, y: 400, width: 70, height: 30))
        addButton.title = "添加"
        addButton.bezelStyle = .rounded
        addButton.target = self
        addButton.action = #selector(addStock)
        container.addSubview(addButton)
        
        let scrollView = NSScrollView(frame: NSRect(x: 20, y: 60, width: 280, height: 320))
        scrollView.scrollerStyle = .overlay
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .bezelBorder
        
        tableView = NSTableView()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 28
        tableView.intercellSpacing = NSSize(width: 3, height: 4)
        tableView.doubleAction = #selector(editStock)
        tableView.target = self
        
        let column1 = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("code"))
        column1.title = "股票代码"
        column1.width = 190
        tableView.addTableColumn(column1)
        
        let column2 = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("action"))
        column2.title = "操作"
        column2.width = 70
        tableView.addTableColumn(column2)
        
        tableView.registerForDraggedTypes([.string])
        
        scrollView.documentView = tableView
        container.addSubview(scrollView)
        
        let quitButton = NSButton(frame: NSRect(x: 20, y: 20, width: 280, height: 30))
        quitButton.title = "退出应用"
        quitButton.bezelStyle = .rounded
        quitButton.target = self
        quitButton.action = #selector(quitApp)
        container.addSubview(quitButton)
        
        contentView = container
    }
    
    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    func showWindow() {
        NSApp.setActivationPolicy(.regular)
        makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        makeFirstResponder(inputField)
        inputField.layer?.borderColor = NSColor.systemYellow.cgColor
        tableView.reloadData()
    }
    
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        orderOut(nil)
        NSApp.setActivationPolicy(.accessory)
        return false
    }
    
    @objc func addStock() {
        let code = inputField.stringValue.trimmingCharacters(in: .whitespaces)
        guard !code.isEmpty else { return }
        
        guard code.range(of: "^(sh|sz)\\d{6}$", options: .regularExpression) != nil else {
            showToast("格式错误：请输入 sh 或 sz 开头 + 6位数字")
            return
        }
        
        stockBar.stocks.append(Stock(code: code))
        stockBar.saveConfig()
        stockBar.updateStock()
        inputField.stringValue = ""
        tableView.reloadData()
    }
    
    func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        if commandSelector == #selector(NSResponder.insertNewline(_:)) {
            addStock()
            return true
        }
        return false
    }
    
    func controlTextDidBeginEditing(_ obj: Notification) {
        inputField.layer?.borderColor = NSColor.systemYellow.cgColor
    }
    
    func controlTextDidEndEditing(_ obj: Notification) {
        inputField.layer?.borderColor = NSColor.lightGray.cgColor
    }
    
    func showToast(_ message: String) {
        let alert = NSAlert()
        alert.messageText = "提示"
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "确定")
        alert.beginSheetModal(for: self)
    }
    
    @objc func deleteStock(_ sender: NSButton) {
        stockBar.stocks.remove(at: sender.tag)
        stockBar.saveConfig()
        stockBar.updateStock()
        tableView.reloadData()
    }
    
    func numberOfRows(in tableView: NSTableView) -> Int {
        return stockBar.stocks.count
    }
    
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        if tableColumn?.identifier.rawValue == "code" {
            let container = NSView()
            let text = NSTextField(frame: NSRect(x: 5, y: 4, width: 180, height: 20))
            text.stringValue = stockBar.stocks[row].code
            text.isBordered = false
            text.backgroundColor = .clear
            text.isEditable = false
            text.isSelectable = false
            text.tag = row
            container.addSubview(text)
            return container
        } else {
            let container = NSView()
            let button = NSButton(title: "删除", target: self, action: #selector(deleteStock))
            button.bezelStyle = .rounded
            button.controlSize = .small
            button.tag = row
            button.frame = NSRect(x: 5, y: 2, width: 55, height: 24)
            container.addSubview(button)
            return container
        }
    }
    
    @objc func editStock() {
        let row = tableView.clickedRow
        guard row >= 0 else { return }
        
        let alert = NSAlert()
        alert.messageText = "修改股票代码"
        alert.informativeText = "请输入新的股票代码（sh/sz + 6位数字）"
        alert.alertStyle = .informational
        
        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        input.stringValue = stockBar.stocks[row].code
        alert.accessoryView = input
        
        alert.addButton(withTitle: "确定")
        alert.addButton(withTitle: "取消")
        
        alert.beginSheetModal(for: self) { response in
            if response == .alertFirstButtonReturn {
                let code = input.stringValue.trimmingCharacters(in: .whitespaces)
                if code.range(of: "^(sh|sz)\\d{6}$", options: .regularExpression) != nil {
                    self.stockBar.stocks[row].code = code
                    self.stockBar.saveConfig()
                    self.stockBar.updateStock()
                    self.tableView.reloadData()
                } else {
                    self.showToast("格式错误：请输入 sh 或 sz 开头 + 6位数字")
                }
            }
        }
    }
    
    func tableView(_ tableView: NSTableView, pasteboardWriterForRow row: Int) -> NSPasteboardWriting? {
        let item = NSPasteboardItem()
        item.setString(String(row), forType: .string)
        return item
    }
    
    func tableView(_ tableView: NSTableView, validateDrop info: NSDraggingInfo, proposedRow row: Int, proposedDropOperation dropOperation: NSTableView.DropOperation) -> NSDragOperation {
        return dropOperation == .above ? .move : []
    }
    
    func tableView(_ tableView: NSTableView, acceptDrop info: NSDraggingInfo, row: Int, dropOperation: NSTableView.DropOperation) -> Bool {
        guard let item = info.draggingPasteboard.pasteboardItems?.first,
              let rowString = item.string(forType: .string),
              let sourceRow = Int(rowString) else { return false }
        
        let stock = stockBar.stocks.remove(at: sourceRow)
        let targetRow = sourceRow < row ? row - 1 : row
        stockBar.stocks.insert(stock, at: targetRow)
        
        stockBar.saveConfig()
        stockBar.updateStatusBar()
        tableView.reloadData()
        return true
    }
}

let app = NSApplication.shared
let delegate = StockBar()
app.delegate = delegate
app.run()

class MaxLengthFormatter: Formatter {
    var maxLength: Int
    
    init(maxLength: Int) {
        self.maxLength = maxLength
        super.init()
    }
    
    required init?(coder: NSCoder) {
        self.maxLength = 10
        super.init(coder: coder)
    }
    
    override func string(for obj: Any?) -> String? {
        return obj as? String
    }
    
    override func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        obj?.pointee = string as AnyObject
        return true
    }
    
    override func isPartialStringValid(_ partialString: String, newEditingString newString: AutoreleasingUnsafeMutablePointer<NSString?>?, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        return partialString.count <= maxLength
    }
}
