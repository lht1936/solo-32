import AppKit
import CoreGraphics

class ScreenCapture {
    func captureScreen(rect: CGRect) -> NSImage? {
        guard let cgImage = CGDisplayCreateImage(CGMainDisplayID(), rect: rect) else {
            return nil
        }
        return NSImage(cgImage: cgImage, size: rect.size)
    }
    
    func cgImageFromNSImage(_ image: NSImage) -> CGImage? {
        return image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    }
}

class SelectionWindow: NSWindow {
    var onSelectionComplete: ((CGRect) -> Void)?
    private var startPoint: NSPoint?
    private var selectionView: SelectionView!
    private var screenCapture: ScreenCapture!
    
    init(contentRect: NSRect, screenCapture: ScreenCapture) {
        self.screenCapture = screenCapture
        super.init(
            contentRect: contentRect,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        
        self.isOpaque = false
        self.backgroundColor = NSColor.clear
        self.level = .screenSaver
        self.ignoresMouseEvents = false
        
        setupSelectionView()
    }
    
    private func setupSelectionView() {
        selectionView = SelectionView(frame: self.contentView!.bounds)
        selectionView.autoresizingMask = [.width, .height]
        self.contentView?.addSubview(selectionView)
    }
    
    override func mouseDown(with event: NSEvent) {
        startPoint = event.locationInWindow
        selectionView.selectionRect = CGRect(origin: startPoint!, size: .zero)
    }
    
    override func mouseDragged(with event: NSEvent) {
        guard let start = startPoint else { return }
        let current = event.locationInWindow
        let origin = NSPoint(
            x: min(start.x, current.x),
            y: min(start.y, current.y)
        )
        let size = NSSize(
            width: abs(start.x - current.x),
            height: abs(start.y - current.y)
        )
        selectionView.selectionRect = CGRect(origin: origin, size: size)
    }
    
    override func mouseUp(with event: NSEvent) {
        guard let start = startPoint else { return }
        let end = event.locationInWindow
        
        let screenFrame = NSScreen.main!.frame
        let origin = NSPoint(
            x: min(start.x, end.x),
            y: screenFrame.height - max(start.y, end.y)
        )
        let size = NSSize(
            width: abs(start.x - end.x),
            height: abs(start.y - end.y)
        )
        
        if size.width > 10 && size.height > 10 {
            onSelectionComplete?(CGRect(origin: origin, size: size))
        }
        
        close()
    }
    
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 {
            close()
        }
    }
}

class SelectionView: NSView {
    var selectionRect: CGRect = .zero {
        didSet {
            needsDisplay = true
        }
    }
    
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        
        NSColor.black.withAlphaComponent(0.3).setFill()
        bounds.fill()
        
        if !selectionRect.isEmpty {
            let path = NSBezierPath(rect: bounds)
            let selectionPath = NSBezierPath(rect: selectionRect)
            path.append(selectionPath.reversed)
            NSColor.black.withAlphaComponent(0.5).setFill()
            path.fill()
            
            NSColor.white.setStroke()
            selectionPath.lineWidth = 2
            selectionPath.stroke()
        }
    }
}
