import AppKit
import SwiftUI
import AVFoundation

class ResultWindow: NSWindow {
    private var hostingView: NSHostingView<ResultContentView>!
    private let viewModel = ResultViewModel()
    private let speechSynthesizer = AVSpeechSynthesizer()
    
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, defer flag: Bool) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag)
    }
    
    convenience init(contentRect: NSRect) {
        self.init(
            contentRect: contentRect,
            styleMask: [.borderless, .resizable],
            backing: .buffered,
            defer: false
        )
        
        setupWindow()
        setupContent()
    }
    
    private func setupWindow() {
        self.isOpaque = false
        self.backgroundColor = NSColor.clear
        self.level = .floating
        self.ignoresMouseEvents = false
        self.isMovable = true
        self.isMovableByWindowBackground = true
    }
    
    private func setupContent() {
        let contentView = ResultContentView(
            viewModel: viewModel,
            onClose: { [weak self] in self?.close() },
            onSpeakOriginal: { [weak self] in self?.speakOriginal() },
            onSpeakTranslation: { [weak self] in self?.speakTranslation() },
            onCopyOriginal: { [weak self] in self?.copyOriginal() },
            onCopyTranslation: { [weak self] in self?.copyTranslation() }
        )
        
        hostingView = NSHostingView(rootView: contentView)
        hostingView.frame = self.contentView!.bounds
        hostingView.autoresizingMask = [.width, .height]
        self.contentView?.addSubview(hostingView)
    }
    
    func updateResult(original: String, translation: String) {
        viewModel.originalText = original
        viewModel.translatedText = translation
    }
    
    private func speakOriginal() {
        speak(text: viewModel.originalText)
    }
    
    private func speakTranslation() {
        speak(text: viewModel.translatedText)
    }
    
    private func speak(text: String) {
        speechSynthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.5
        utterance.pitchMultiplier = 1.0
        speechSynthesizer.speak(utterance)
    }
    
    private func copyOriginal() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(viewModel.originalText, forType: .string)
    }
    
    private func copyTranslation() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(viewModel.translatedText, forType: .string)
    }
    
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 {
            close()
        }
    }
}

class ResultViewModel: ObservableObject {
    @Published var originalText = ""
    @Published var translatedText = ""
}

struct ResultContentView: View {
    @ObservedObject var viewModel: ResultViewModel
    let onClose: () -> Void
    let onSpeakOriginal: () -> Void
    let onSpeakTranslation: () -> Void
    let onCopyOriginal: () -> Void
    let onCopyTranslation: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("翻译结果")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                        .font(.title2)
                }
                .buttonStyle(.plain)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("原文")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Spacer()
                            Button(action: onSpeakOriginal) {
                                Image(systemName: "speaker.wave.2.fill")
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                            Button(action: onCopyOriginal) {
                                Image(systemName: "doc.on.doc.fill")
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                        }
                        Text(viewModel.originalText)
                            .font(.body)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(NSColor.textBackgroundColor).opacity(0.5))
                            .cornerRadius(8)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("译文")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Spacer()
                            Button(action: onSpeakTranslation) {
                                Image(systemName: "speaker.wave.2.fill")
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                            Button(action: onCopyTranslation) {
                                Image(systemName: "doc.on.doc.fill")
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                        }
                        Text(viewModel.translatedText)
                            .font(.body)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding()
            }
        }
        .frame(minWidth: 400, minHeight: 300)
        .background(VisualEffectView(material: .hudWindow, blendingMode: .behindWindow))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
    }
}

struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
