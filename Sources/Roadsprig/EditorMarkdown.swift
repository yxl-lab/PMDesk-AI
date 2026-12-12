import AppKit
import SwiftUI

/// Keep the native input method, spell checking and undo manager. Commands target
/// only this editor, even when a metadata field was the last first responder.
@MainActor
final class EditorCommands: ObservableObject {
    weak var textView: NSTextView?

    func wrap(_ before: String, _ after: String = "", sample: String) {
        guard let textView else { return }
        if textView.hasMarkedText() { textView.unmarkText() }
        textView.window?.makeFirstResponder(textView)
        let range = textView.selectedRange()
        let text = (textView.string as NSString).substring(with: range)
        let inside = text.isEmpty ? sample : text
        textView.insertText(before + inside + after, replacementRange: range)
        let selection = NSRange(location: range.location + before.utf16.count, length: inside.utf16.count)
        textView.setSelectedRange(selection)
        textView.scrollRangeToVisible(selection)
    }

    func append(_ addition: String) {
        guard let textView else { return }
        if textView.hasMarkedText() { textView.unmarkText() }
        textView.window?.makeFirstResponder(textView)
        let separator = textView.string.isEmpty ? "" : "\n\n"
        let range = NSRange(location: textView.string.utf16.count, length: 0)
        textView.insertText(separator + addition, replacementRange: range)
        textView.scrollRangeToVisible(textView.selectedRange())
    }
}

struct MarkdownInput: NSViewRepresentable {
    @Binding var text: String
    let commands: EditorCommands
    let accessibilityLabel: String

    final class Coordinator: NSObject, NSTextViewDelegate {
        var text: Binding<String>
        init(_ text: Binding<String>) { self.text = text }

        func textDidChange(_ notification: Notification) {
            guard let view = notification.object as? NSTextView else { return }
            text.wrappedValue = view.string
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator($text) }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSTextView.scrollableTextView()
        let view = scroll.documentView as! NSTextView
        scroll.drawsBackground = false
        scroll.hasHorizontalScroller = false
        view.drawsBackground = false
        view.isRichText = false
        view.importsGraphics = false
        view.allowsUndo = true
        view.isAutomaticQuoteSubstitutionEnabled = false
        view.isAutomaticDashSubstitutionEnabled = false
        view.isAutomaticTextReplacementEnabled = false
        view.isHorizontallyResizable = false
        view.textContainer?.widthTracksTextView = true
        view.textContainerInset = NSSize(width: 20, height: 16)
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 4
        paragraph.paragraphSpacing = 4
        view.defaultParagraphStyle = paragraph
        view.font = .systemFont(ofSize: 14)
        view.textColor = .textColor
        view.setAccessibilityLabel(accessibilityLabel)
        view.string = text
        commands.textView = view
        view.delegate = context.coordinator
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let view = scroll.documentView as? NSTextView else { return }
        context.coordinator.text = $text
        // SwiftUI can issue an update in the middle of a Pinyin composition.
        guard view.string != text, !view.hasMarkedText() else { return }
        view.string = text
    }
}

struct EditorPreview: View {
    let text: String

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 6) {
                ForEach(Array(MarkdownBlock.parse(text).enumerated()), id: \.offset) { _, block in
                    block.view
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .font(.system(size: 14))
            .lineSpacing(3)
            .textSelection(.enabled)
            .padding(.horizontal, 25)
            .padding(.vertical, 16)
        }
        .environment(
            \.openURL,
            OpenURLAction { url in
                ["http", "https", "mailto"].contains(url.scheme?.lowercased() ?? "") ? .systemAction : .discarded
            })
    }
}

private enum MarkdownBlock {
    case heading(Int, String)
    case paragraph(String)
    case bullet(String, Bool?)
    case quote(String)
    case code(String)
    case divider
    case gap

    static func parse(_ text: String) -> [MarkdownBlock] {
        var result = [MarkdownBlock]()
        var inCode = false
        var lines: [String] = []
        for raw in text.components(separatedBy: "\n") {
            let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.hasPrefix("```") {
                if inCode {
                    result.append(.code(lines.joined(separator: "\n")))
                    lines.removeAll()
                }
                inCode.toggle()
            } else if inCode {
                lines.append(raw)
            } else if line.isEmpty {
                result.append(.gap)
            } else if line == "---" || line == "***" {
                result.append(.divider)
            } else if let depth = (1...6).first(where: { line.hasPrefix(String(repeating: "#", count: $0) + " ") }) {
                result.append(.heading(depth, String(line.dropFirst(depth + 1))))
            } else if line.hasPrefix("> ") {
                result.append(.quote(String(line.dropFirst(2))))
            } else if line.hasPrefix("- [ ] ") || line.lowercased().hasPrefix("- [x] ") {
                result.append(.bullet(String(line.dropFirst(6)), !line.hasPrefix("- [ ] ")))
            } else if line.hasPrefix("- ") || line.hasPrefix("* ") {
                result.append(.bullet(String(line.dropFirst(2)), nil))
            } else {
                result.append(.paragraph(line))
            }
        }
        if inCode { result.append(.code(lines.joined(separator: "\n"))) }
        return result
    }

    private func inline(_ text: String) -> Text {
        let rendered = try? AttributedString(
            markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))
        return Text(rendered ?? AttributedString(text))
    }

    @ViewBuilder var view: some View {
        switch self {
        case let .heading(depth, text):
            inline(text).font(.system(size: depth == 1 ? 22 : (depth == 2 ? 18 : 15), weight: .semibold))
                .padding(.top, 5)
        case let .paragraph(text):
            inline(text)
        case let .bullet(text, checked):
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                if let checked {
                    Image(systemName: checked ? "checkmark.square.fill" : "square")
                        .foregroundStyle(checked ? Color.accentColor : Color.secondary)
                } else {
                    Text("•").foregroundStyle(.secondary)
                }
                inline(text)
            }.padding(.leading, 3)
        case let .quote(text):
            inline(text).italic().foregroundStyle(.secondary).padding(.leading, 12)
                .overlay(alignment: .leading) { Capsule().fill(.tint).frame(width: 3) }
        case let .code(text):
            Text(verbatim: text).font(.system(size: 12, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12).background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
        case .divider:
            Divider()
        case .gap:
            Color.clear.frame(height: 3)
        }
    }
}
