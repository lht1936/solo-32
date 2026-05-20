import SwiftUI
import AppKit

@main
struct ScreenTranslateApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var selectionWindow: SelectionWindow?
    var resultWindow: ResultWindow?
    let hotKeyManager = HotKeyManager.shared
    let screenCapture = ScreenCapture()
    let ocrProcessor = OCRProcessor()
    let translator = Translator()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        hotKeyManager.setupHotKeys()
        hotKeyManager.onSelectionMode = { [weak self] in
            self?.startSelectionMode()
        }
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "bubble.left.and.bubble.right", accessibilityDescription: "Screen Translate")
            button.action = #selector(statusItemClicked)
        }
        
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "划词翻译 (⌥⌘T)", action: #selector(startSelectionMode), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(NSApplication.terminate), keyEquivalent: "q"))
        statusItem.menu = menu
    }
    
    @objc private func statusItemClicked() {
        statusItem.menu?.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
    }
    
    @objc private func startSelectionMode() {
        selectionWindow = SelectionWindow(contentRect: NSScreen.main?.frame ?? .zero, screenCapture: screenCapture)
        selectionWindow?.onSelectionComplete = { [weak self] selectedRect in
            self?.processSelection(selectedRect)
        }
        selectionWindow?.orderFront(nil)
        selectionWindow?.makeKeyAndOrderFront(nil)
    }
    
    private func processSelection(_ rect: CGRect) {
        guard let image = screenCapture.captureScreen(rect: rect) else { return }
        
        ocrProcessor.recognizeText(in: image) { [weak self] result in
            switch result {
            case .success(let text):
                guard !text.isEmpty else { return }
                self?.translator.translate(text: text) { translation in
                    DispatchQueue.main.async {
                        self?.showResultWindow(original: text, translation: translation)
                    }
                }
            case .failure(let error):
                print("OCR Error: \(error.localizedDescription)")
            }
        }
    }
    
    private func showResultWindow(original: String, translation: String) {
        let mouseLocation = NSEvent.mouseLocation
        let windowRect = NSRect(x: mouseLocation.x - 200, y: mouseLocation.y - 200, width: 400, height: 300)
        
        resultWindow = ResultWindow(contentRect: windowRect)
        resultWindow?.updateResult(original: original, translation: translation)
        resultWindow?.orderFront(nil)
        resultWindow?.makeKeyAndOrderFront(nil)
    }
}
