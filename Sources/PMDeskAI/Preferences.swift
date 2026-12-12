import SwiftUI

struct LanguagePicker: View {
    @ObservedObject var store: Store
    var body: some View {
        Picker(store.zh ? "界面语言" : "Language", selection: $store.language) {
            Text(store.zh ? "跟随系统" : "System").tag("auto")
            Text("English").tag("en")
            Text("简体中文").tag("zh")
        }.labelsHidden().pickerStyle(.segmented).frame(width: 266)
    }
}

struct Welcome: View {
    @ObservedObject var store: Store
    private var zh: Bool { store.zh }

    var body: some View {
        GeometryReader { geo in
            let column = max(454, min(672, geo.size.width * 0.485))
            let icon = min(118, max(90, column * 0.19))
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer()
                    BrandMark()
                        .frame(width: icon, height: icon)
                        .shadow(color: Color.black.opacity(0.10), radius: 11, y: 7)
                        .padding(.leading, -icon * 0.016)
                        .padding(.bottom, 17)
                    BrandLockup(zh: zh, showIcon: false)
                        .padding(.bottom, 16)
                    if store.recovery {
                        recovery
                    } else {
                        Text(Brand.tagline(zh))
                            .font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.accentInk)
                            .padding(.bottom, 8)
                        Text(
                            zh
                                ? "用示例体验从反馈到复盘的流程，或创建自己的产品。\n数据保存在这台 Mac 上，无需配置 AI 即可开始。"
                                : "Explore a sample product or start your own. Your work stays on this Mac. You can connect an AI model at any time."
                        )
                        .font(.system(size: 15)).foregroundStyle(Color.dim)
                        .lineSpacing(5).fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 29)
                        Button(zh ? "体验「小满协作」示例" : "Explore the Canopy sample") {
                            store.add(Sample.product(zh: zh))
                        }
                        .buttonStyle(WelcomeAction(primary: true))
                        Button(zh ? "创建空白产品" : "Start with a blank product") {
                            store.panel = .product(false)
                        }
                        .buttonStyle(WelcomeAction(primary: false))
                        .padding(.top, 11)
                    }
                    Spacer()
                }
                .frame(width: min(454, column * 0.84), alignment: .leading)
                .overlay(alignment: .bottom) {
                    HStack(spacing: 12) {
                        Menu {
                            Picker(zh ? "界面语言" : "Language", selection: $store.language) {
                                Text(zh ? "跟随系统" : "Use system language").tag("auto")
                                Text("English").tag("en")
                                Text("简体中文").tag("zh")
                            }
                        } label: {
                            Label(zh ? "简体中文" : "English", systemImage: "globe")
                        }
                        .fixedSize().menuStyle(.borderlessButton)
                        .accessibilityLabel(zh ? "切换语言" : "Change language")
                        Spacer()
                        if !store.recovery {
                            Button {
                                store.load(csv: false)
                            } label: {
                                Label(
                                    zh ? "导入 JSON 备份…" : "Import a JSON backup…", systemImage: "square.and.arrow.down")
                            }.buttonStyle(.plain).foregroundStyle(Color.accentInk)
                        }
                    }
                    .font(.system(size: 13, weight: .medium)).padding(.bottom, 30)
                }
                .frame(width: column, height: geo.size.height)
                .background(Color.paper)
                // Keep the ribbon's left fold in view as the window gets taller.
                BrandArtwork()
                    .frame(width: max(geo.size.height * 1.17, geo.size.width - column), height: geo.size.height)
                    .frame(width: max(0, geo.size.width - column), alignment: .leading)
                    .clipped().allowsHitTesting(false)
            }
        }
    }

    @ViewBuilder private var recovery: some View {
        Label(zh ? "无法读取产品库" : "Unable to open your library", systemImage: "exclamationmark.triangle")
            .foregroundStyle(Color.amber).font(.headline)
        Text(
            zh
                ? "原始文件仍保存在这台 Mac 上。请尝试恢复上次保存，或在访达中检查存储目录。"
                : "Your original file is still on this Mac. Try restoring the previous save or open the data folder in Finder."
        ).foregroundStyle(Color.dim).font(.system(size: 15)).lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true).padding(.vertical, 18)
        Button(zh ? "恢复上次保存" : "Restore previous save") { store.restorePrevious() }
            .buttonStyle(WelcomeAction(primary: true))
        Button(zh ? "在访达中打开" : "Show in Finder") { NSWorkspace.shared.open(Store.folder) }
            .buttonStyle(WelcomeAction(primary: false)).padding(.top, 11)
    }
}

private struct WelcomeAction: ButtonStyle {
    let primary: Bool
    @State private var hover = false
    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        configuration.label
            .font(.system(size: 15, weight: primary ? .semibold : .medium))
            .foregroundStyle(primary ? Color.workspaceActionText : Color.ink)
            .frame(maxWidth: .infinity).frame(height: 49)
            .background(primary ? Color.workspaceAction : Color.tone(0xeff4ff, 0x272f45), in: shape)
            .overlay(shape.strokeBorder(primary ? Color.clear : Color.hairline))
            .overlay(shape.fill(Color.black.opacity(configuration.isPressed ? 0.14 : hover ? 0.05 : 0)))
            .contentShape(shape)
            .onHover { hover = $0 }
    }
}

struct Preferences: View {
    @ObservedObject var store: Store
    @State private var tab = 0
    @State private var confirm = false
    var zh: Bool { store.zh }
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(zh ? "设置" : "Settings").font(.title3.bold()).foregroundStyle(Color.ink)
                Spacer()
                Picker(zh ? "设置分类" : "Settings section", selection: $tab) {
                    Text(zh ? "通用" : "General").tag(0)
                    Text(zh ? "数据" : "Data").tag(1)
                    Text(zh ? "AI 模型" : "AI model").tag(2)
                }.pickerStyle(.segmented).labelsHidden().frame(width: 275)
                Spacer()
                Button(zh ? "完成" : "Done") { store.panel = nil }.keyboardShortcut(.cancelAction)
                    .buttonStyle(.borderedProminent)
            }.padding(.horizontal, 21).frame(height: 60).background(Color.rail)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    if tab == 0 { general }
                    if tab == 1 { storage }
                    if tab == 2 { AISettingsView(zh: zh) }
                }.padding(21).frame(maxWidth: .infinity, alignment: .leading)
            }.id(tab)
        }.frame(width: 570, height: 500).background(Color.paper)
            .alert(zh ? "撤销最近一次保存？" : "Undo the last library change?", isPresented: $confirm) {
                Button(zh ? "取消" : "Cancel", role: .cancel) {}
                Button(zh ? "撤销" : "Undo", role: .destructive) { store.restorePrevious() }
            } message: {
                Text(
                    zh
                        ? "整个产品库将回到最近一次写入前，包括产品切换和导入。"
                        : "Restores all products to the state before the last write. Switching products and importing data count as writes."
                )
            }
    }
    @ViewBuilder var general: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(zh ? "界面语言" : "Language", systemImage: "globe")
                    .foregroundStyle(Color.ink).fontWeight(.medium)
                Spacer()
                LanguagePicker(store: store)
            }
            HStack {
                Label(zh ? "外观" : "Appearance", systemImage: "circle.lefthalf.filled")
                    .foregroundStyle(Color.ink).fontWeight(.medium)
                Spacer()
                Picker(zh ? "外观" : "Appearance", selection: $store.theme) {
                    Text(zh ? "跟随系统" : "System").tag("auto")
                    Text(zh ? "浅色" : "Light").tag("light")
                    Text(zh ? "深色" : "Dark").tag("dark")
                }.labelsHidden().pickerStyle(.segmented).frame(width: 266)
            }
            Text(
                zh
                    ? "切换界面语言会保留所有原文。模板语言可在编辑器中单独选择。"
                    : "Changing the app language leaves your writing untouched. Choose a template language in the editor."
            ).font(.callout).foregroundStyle(Color.dim).lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }.padding(16).background(Color.rail, in: RoundedRectangle(cornerRadius: 11))
        Text(zh ? "键盘快捷键" : "Keyboard shortcuts")
            .font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.ink).padding(.top, 4)
        Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 7) {
            shortcut("⌘ K", zh ? "搜索记录、打开页面或执行命令" : "Find items, visit a page or run a command")
            shortcut("⌘ N", zh ? "在当前页面新建记录" : "New item on the current page")
            shortcut("⇧ ⌘ F", zh ? "记录用户反馈" : "Capture feedback")
            shortcut("⌘ 1 – 7", zh ? "打开常用页面，从今日到需求文档" : "Jump to a page from Today through Product specs")
            shortcut("⇧ ⌘ L", zh ? "追踪记录之间的关联" : "Trace links between items")
            shortcut("⌘ S", zh ? "保存编辑" : "Save changes")
            shortcut("⌃ ⌘ S", zh ? "切换侧边栏" : "Toggle sidebar")
        }
    }
    private func shortcut(_ key: String, _ name: String) -> some View {
        GridRow {
            Text(key).font(.system(size: 12, weight: .medium)).foregroundStyle(Color.accentInk)
                .frame(width: 68, height: 23).card(5)
            Text(name).foregroundStyle(Color.ink)
        }
    }
    @ViewBuilder var storage: some View {
        Label(zh ? "产品库" : "All products", systemImage: "externaldrive").font(.headline).foregroundStyle(Color.ink)
        Text(
            zh
                ? "JSON 备份包含全部产品、关联和文档历史，不含 API 密钥。备份是明文文件，请妥善保管。导入会添加独立副本。"
                : "JSON backups include every product, link and document revision. API keys stay in Keychain. Store the plain-text file carefully. Import adds separate copies."
        ).foregroundStyle(Color.dim).lineSpacing(2)
        HStack {
            Button(zh ? "导出备份…" : "Back up…") { store.export(csv: false) }.disabled(store.current == nil)
            Button(zh ? "导入备份…" : "Import backup…") { store.load(csv: false) }
            Button(zh ? "撤销上次更改…" : "Undo last change…") { confirm = true }
        }
        Divider()
        if let current = store.current {
            Label(current.name, systemImage: "square.stack").font(.headline).foregroundStyle(Color.ink)
            Text(
                zh
                    ? "导入 UTF-8 CSV，至少含 title 列。指标数据使用 metric,date,value。完整迁移请使用 JSON。"
                    : "Import a UTF-8 CSV with a title column. Use metric,date,value for metric readings. Choose JSON for full fidelity."
            ).foregroundStyle(Color.dim).lineSpacing(2)
            HStack {
                Button(zh ? "导入 CSV…" : "Import CSV…") { store.load(csv: true) }
                Button(zh ? "导出 CSV…" : "Export CSV…") { store.export(csv: true) }
            }
        }
        Divider()
        HStack {
            Menu(zh ? "添加示例产品" : "Add a sample product") {
                Button("Canopy · English") { if store.add(Sample.product(zh: false)) { store.panel = nil } }
                Button("小满协作 · 简体中文") { if store.add(Sample.product(zh: true)) { store.panel = nil } }
            }.fixedSize()
            Spacer()
            Button(zh ? "打开本地目录" : "Show data folder") { NSWorkspace.shared.open(Store.folder) }
        }
    }
}

struct ProductForm: View {
    @ObservedObject var store: Store
    let edit: Bool
    @State private var product = Product(name: "")
    @State private var confirm = false
    var zh: Bool { store.zh }
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(edit ? (zh ? "产品资料" : "Product details") : (zh ? "新建产品" : "New product")).font(.title2.bold())
            TextField(zh ? "产品名称" : "Product name", text: $product.name).textFieldStyle(.roundedBorder).controlSize(
                .large)
            Text(zh ? "愿景与目标" : "Vision & goals").font(.headline)
            TextEditor(text: $product.vision).font(.body).padding(8).scrollContentBackground(.hidden).frame(height: 100)
                .card(8)
            HStack {
                if edit { Button(zh ? "删除产品…" : "Delete product…", role: .destructive) { confirm = true } }
                Spacer()
                Button(zh ? "取消" : "Cancel") { store.panel = nil }.keyboardShortcut(.cancelAction)
                Button(zh ? "保存" : "Save") {
                    product.name = product.name.trimmed
                    if edit ? store.changeProduct(product) : store.add(product) { store.panel = nil }
                }.keyboardShortcut(.defaultAction).buttonStyle(.borderedProminent).disabled(
                    product.name.trimmed.isEmpty)
            }
        }.padding(24).frame(width: 500).background(Color.paper).onAppear {
            if edit, let current = store.current { product = current }
        }
        .alert(zh ? "删除当前产品和全部记录？" : "Delete this product and all its items?", isPresented: $confirm) {
            Button(zh ? "取消" : "Cancel", role: .cancel) {}
            Button(zh ? "删除" : "Delete", role: .destructive) { if store.removeCurrent() { store.panel = nil } }
        } message: {
            Text(product.name + " · " + String(product.items.count) + (zh ? " 条记录" : " items"))
        }
    }
}
