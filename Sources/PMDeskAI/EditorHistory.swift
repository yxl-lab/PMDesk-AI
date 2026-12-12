import SwiftUI

struct EditorHistory: View {
    let revisions: [Revision]
    let zh: Bool
    let restore: (Revision) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selected: UUID?
    @State private var confirming = false

    var body: some View {
        let revision = revisions.first { $0.id == selected } ?? revisions.first
        VStack(spacing: 0) {
            HStack {
                Label(zh ? "历史版本" : "Version history", systemImage: "clock.arrow.circlepath").font(.headline)
                Spacer()
                Button(zh ? "关闭" : "Close") { dismiss() }.keyboardShortcut(.cancelAction)
            }.padding(16)
            Divider()
            HStack(spacing: 0) {
                List(revisions, selection: $selected) { record in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(record.title).font(.body.weight(.medium)).lineLimit(1)
                        Text(record.date, format: .dateTime.year().month().day().hour().minute().second())
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(.vertical, 4)
                }.frame(width: 200)
                Divider()
                if let revision {
                    EditorPreview(text: "# " + revision.title + "\n\n" + revision.body).id(revision.id)
                }
            }
            Divider()
            HStack {
                Text(zh ? "仅恢复标题和正文。保存后生效。" : "Restores the title and text when you save.")
                    .font(.callout).foregroundStyle(.secondary)
                Spacer()
                Button(zh ? "恢复到此版本" : "Restore this version") { confirming = true }
                    .buttonStyle(.borderedProminent).disabled(revision == nil)
            }.padding(16)
        }
        .frame(width: 692, height: 492)
        .onAppear { selected = revisions.first?.id }
        .alert(zh ? "替换当前草稿的标题和正文？" : "Replace the title and text of this draft?", isPresented: $confirming) {
            Button(zh ? "恢复" : "Restore") {
                if let revision { restore(revision) }
                dismiss()
            }
            Button(zh ? "取消" : "Cancel", role: .cancel) {}
        } message: {
            Text(zh ? "未保存的文字将丢失，其他属性保持不变。" : "Unsaved text will be lost. Other fields stay the same.")
        }
    }
}

struct EditorFlow: View {
    let text: String
    let zh: Bool

    private var steps: [String] {
        text.components(separatedBy: .newlines).compactMap { raw in
            let line = raw.trimmed
            guard !line.isEmpty, !line.hasPrefix("#"), !line.hasPrefix(">") else { return nil }
            return line.hasPrefix("- ") ? String(line.dropFirst(2)) : line
        }
    }

    var body: some View {
        let nodes = steps
        ScrollView {
            LazyVStack(spacing: 5) {
                ForEach(nodes.indices, id: \.self) { index in
                    if index > 0 {
                        Image(systemName: "arrow.down").foregroundStyle(.secondary)
                    }
                    HStack(spacing: 13) {
                        Text(String(index + 1)).font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(.white).frame(width: 23, height: 23).background(Color.brandBlue, in: Circle())
                        Text(nodes[index]).font(.system(size: 14, weight: .medium)).textSelection(.enabled)
                        Spacer()
                    }
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .frame(maxWidth: 370, alignment: .leading)
                    .background(Color.brandBlue.opacity(0.065), in: RoundedRectangle(cornerRadius: 11))
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.brandBlue.opacity(0.22)))
                }
                if !text.isEmpty {
                    Text(
                        zh
                            ? "每行代表一个步骤。以 # 或 > 开头的行会被忽略。"
                            : "Each line is a step. Lines starting with # or > are skipped."
                    )
                    .font(.caption).foregroundStyle(.secondary).padding(.top, 12)
                }
            }.padding(20)
        }
    }
}
