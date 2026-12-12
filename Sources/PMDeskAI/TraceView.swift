import SwiftUI
import UniformTypeIdentifiers

struct TraceView: View {
    @ObservedObject var store: Store
    let root: UUID
    @State private var selection: Kind = .feedback
    @State private var quotes = false
    @State private var problem: String?
    private var zh: Bool { store.zh }

    var body: some View {
        if let brief = ReleaseBrief(id: root, items: store.items, zh: zh, locale: store.locale) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Label(zh ? "发布简报" : "Release brief", systemImage: "flag.fill").foregroundStyle(Color.accentInk).font(
                        .headline)
                    Spacer()
                    Button(zh ? "编辑里程碑" : "Edit milestone") { open(brief.release) }
                    Button(zh ? "完成" : "Done") { store.panel = nil }.keyboardShortcut(.cancelAction)
                }.padding(.horizontal, 22).frame(height: 54)
                Divider()
                VStack(alignment: .leading, spacing: 10) {
                    Text(brief.release.title).font(.title.bold()).foregroundStyle(Color.ink).lineLimit(1)
                    Text(brief.detail(brief.release)).foregroundStyle(Color.dim)
                    if !brief.risks.isEmpty {
                        Label(
                            brief.risks.joined(separator: zh ? "，" : "  ·  "), systemImage: "exclamationmark.triangle"
                        )
                        .foregroundStyle(Color.amber).fontWeight(.medium)
                    }
                }.padding(22).frame(maxWidth: .infinity, alignment: .leading).background(Color.mist)
                Divider()
                HStack(spacing: 0) {
                    VStack(spacing: 6) {
                        ForEach(brief.groups) { group in
                            Button {
                                selection = group.kind
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: group.symbol).frame(width: 19)
                                    Text(group.title)
                                    Spacer()
                                    Text(String(group.items.count)).monospacedDigit()
                                }.foregroundStyle(selection == group.kind ? Color.accentInk : Color.ink)
                                    .padding(.horizontal, 10).frame(height: 36)
                            }.buttonStyle(HoverButton(selected: selection == group.kind))
                        }
                        Spacer()
                    }.padding(12).frame(width: 221)
                    Divider()
                    if let group = brief.groups.first(where: { $0.kind == selection }) {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 14) {
                                ForEach(group.items) { item in
                                    Button {
                                        open(item)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 7) {
                                            HStack {
                                                Image(systemName: item.kind.icon).foregroundStyle(Color.accentInk)
                                                Text(item.title).font(.headline).lineLimit(2)
                                                Spacer()
                                                Image(systemName: "arrow.up.right").foregroundStyle(Color.dim).font(
                                                    .caption)
                                            }
                                            Text(brief.detail(item)).font(.callout).foregroundStyle(Color.dim)
                                            if !item.body.isEmpty {
                                                Text(item.body.replacingOccurrences(of: "## ", with: "")).lineLimit(3)
                                                    .lineSpacing(3)
                                            }
                                        }.multilineTextAlignment(.leading).padding(15).card(10)
                                    }.buttonStyle(.plain)
                                }
                                Button {
                                    store.afterDismiss { store.create(group.kind, from: brief.release) }
                                } label: {
                                    Label((zh ? "关联新" : "Add linked ") + group.kind.single(zh), systemImage: "plus")
                                        .foregroundStyle(Color.accentInk)
                                }.buttonStyle(.plain)
                            }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
                        }.id(selection)
                    }
                }
                Divider()
                HStack(spacing: 12) {
                    Toggle(zh ? "附上反馈原文" : "Include feedback quotes", isOn: $quotes)
                    Spacer()
                    Button(zh ? "起草复盘" : "Draft retrospective") {
                        let body =
                            brief.markdown(includeQuotes: quotes)
                            + (zh
                                ? "\n## 哪些假设得到验证？\n\n## 下一步与负责人\n"
                                : "\n## What did we learn?\n\n## Follow-ups and owners\n")
                        let draft = Item(
                            kind: .meeting, title: brief.release.title + (zh ? " · 上线复盘" : " retrospective"),
                            body: body, links: [root])
                        store.afterDismiss { store.panel = .edit(draft) }
                    }
                    Button(zh ? "导出 Markdown…" : "Export Markdown…") { export(brief) }.buttonStyle(.borderedProminent)
                }.padding(18)
            }.background(Color.paper).frame(
                width: 815, height: min(610, (NSScreen.main?.visibleFrame.height ?? 768) - 70)
            )
            .alert(
                zh ? "无法导出" : "Export failed",
                isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })
            ) {
                Button(zh ? "好" : "OK") { problem = nil }
            } message: {
                Text(problem ?? "")
            }
        }
    }
    func open(_ item: Item) { store.afterDismiss { store.open(id: item.id) } }
    func export(_ brief: ReleaseBrief) {
        let dialog = NSSavePanel()
        dialog.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        dialog.nameFieldStringValue = Brand.name + (zh ? "-发布简报.md" : "-brief.md")
        guard dialog.runModal() == .OK, let url = dialog.url else { return }
        do { try brief.markdown(includeQuotes: quotes).write(to: url, atomically: true, encoding: .utf8) } catch {
            problem = error.localizedDescription
        }
    }
}
