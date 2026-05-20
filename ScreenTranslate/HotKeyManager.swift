import AppKit
import Carbon

class HotKeyManager {
    static let shared = HotKeyManager()
    var onSelectionMode: (() -> Void)?
    
    private init() {}
    
    func setupHotKeys() {
        NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.modifierFlags.contains([.option, .command]) && event.characters == "t" {
                self?.onSelectionMode?()
            }
        }
        
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.modifierFlags.contains([.option, .command]) && event.characters == "t" {
                self?.onSelectionMode?()
                return nil
            }
            return event
        }
    }
}
