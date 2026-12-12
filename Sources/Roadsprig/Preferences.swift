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
    @State private var name = ""
    private var zh: Bool { store.zh }
    var body: some View {
        VStack(spacing: 24) {
            LanguagePicker(store: store)
            VStack(spacing: 12) {
                SprigMark().frame(width: 75, height: 75).shadow(color: .sprig.opacity(0.16), radius: 10, y: 6)
                Text("Roadsprig").font(.system(size: 34, weight: .bold, design: .rounded))
                Text(zh ? "让每次上线，都有用户需求可追溯。" : "Trace every release back to a customer need.")
                    .font(.system(size: 16)).foregroundStyle(Color.dim)
            }
            if store.recovery {
                Text(
                    zh
                        ? "无法读取数据库。原文件已保留，尝试恢复上次保存或打开存储目录。"
                        : "Can’t open your database. The original is untouched. Try the previous save or inspect the data folder."
                )
                HStack {
                    Button(zh ? "恢复上次保存" : "Restore previous save") { store.restorePrevious() }
                    Button(zh ? "打开目录" : "Show in Finder") { NSWorkspace.shared.open(Store.folder) }
                }
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    Text(zh ? "创建第一个产品" : "Create your first product").font(.headline)
                    HStack(spacing: 12) {
                        TextField(zh ? "产品名称" : "Product name", text: $name).textFieldStyle(.roundedBorder).controlSize(
                            .large
                        )
                        .onSubmit { if !name.trimmed.isEmpty { store.add(Product(name: name.trimmed)) } }
                        Button(zh ? "开始使用" : "Get started") { store.add(Product(name: name.trimmed)) }
                            .buttonStyle(.borderedProminent).controlSize(.large).disabled(name.trimmed.isEmpty)
                    }
                    Divider()
                    Button {
                        store.add(Sample.product(zh: zh))
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "map.fill").font(.title2).foregroundStyle(Color.leaf)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(zh ? "体验「小满协作」示例" : "Explore Canopy, a sample product").fontWeight(.semibold)
                                Text(zh ? "跟随一条用户反馈，了解需求、发布和复盘。" : "Follow a customer quote from discovery to launch.")
                                    .font(.callout).foregroundStyle(Color.dim)
                            }
                            Spacer()
                            Image(systemName: "arrow.right").foregroundStyle(Color.leaf)
                        }.padding(.vertical, 6)
                    }.buttonStyle(.plain)
                }.padding(24).frame(width: 465).card(16)
                Button(zh ? "从 JSON 备份导入…" : "Import a JSON backup…") { store.load(csv: false) }.buttonStyle(.link)
            }
            Label(zh ? "数据保存在这台 Mac 上，无需登录。" : "Stored on this Mac. No account required.", systemImage: "lock")
                .foregroundStyle(Color.dim).font(.callout)
        }.padding().frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                LinearGradient(colors: [Color.rail, .paper], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea())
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
                Text(zh ? "设置" : "Settings").font(.title3.bold())
                Spacer()
                Picker("", selection: $tab) {
                    Text(zh ? "通用" : "General").tag(0)
                    Text(zh ? "数据" : "Data").tag(1)
                    Text(zh ? "AI 模型" : "AI model").tag(2)
                }.pickerStyle(.segmented).labelsHidden().frame(width: 275)
                Spacer()
                Button(zh ? "完成" : "Done") { store.panel = nil }.keyboardShortcut(.cancelAction)
            }.padding(18)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if tab == 0 { general }
                    if tab == 1 { storage }
                    if tab == 2 { AISettingsView(zh: zh) }
                }.padding(24).frame(maxWidth: .infinity, alignment: .leading)
            }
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
        HStack {
            Text(zh ? "界面语言" : "Language")
            Spacer()
            LanguagePicker(store: store)
        }
        HStack {
            Text(zh ? "外观" : "Appearance")
            Spacer()
            Picker("", selection: $store.theme) {
                Text(zh ? "跟随系统" : "System").tag("auto")
                Text(zh ? "浅色" : "Light").tag("light")
                Text(zh ? "深色" : "Dark").tag("dark")
            }.labelsHidden().pickerStyle(.segmented).frame(width: 266)
        }
        Text(
            zh
                ? "切换界面语言会保留所有原文。模板语言可在编辑器中单独选择。"
                : "Changing languages keeps your work intact. Choose a template language in the editor."
        ).font(.callout).foregroundStyle(.secondary)
        Divider()
        Text(zh ? "键盘快捷键" : "Keyboard shortcuts").font(.headline)
        Grid(alignment: .leading, horizontalSpacing: 32, verticalSpacing: 10) {
            shortcut("⌘ K", zh ? "搜索记录、打开页面或执行命令" : "Find items, visit a page or run a command")
            shortcut("⌘ N", zh ? "在当前页面新建" : "New item on the current page")
            shortcut("⇧ ⌘ F", zh ? "记录用户反馈" : "Capture feedback")
            shortcut(
                "⌘ 1 – 7", zh ? "从今日到需求文档的常用页面" : "Jump to Today, Feedback, Backlog, Roadmap, Board, Metrics or Specs")
            shortcut("⌘ S", zh ? "保存编辑" : "Save changes")
            shortcut("⌃ ⌘ S", zh ? "切换侧边栏" : "Toggle sidebar")
        }
    }
    func shortcut(_ key: String, _ name: String) -> some View {
        GridRow {
            Text(key).fontWeight(.medium).foregroundStyle(Color.leaf)
            Text(name)
        }
    }
    @ViewBuilder var storage: some View {
        Text(zh ? "产品库" : "All products").font(.headline)
        Text(
            zh
                ? "JSON 备份包含全部产品、关联和文档历史，不含 API 密钥。备份是明文文件，请妥善保管。导入会添加独立副本。"
                : "JSON backups include every product, link and document revision. API keys stay in Keychain. Store the plain-text file carefully. Import adds separate copies."
        ).foregroundStyle(.secondary)
        HStack {
            Button(zh ? "导出备份…" : "Back up…") { store.export(csv: false) }.disabled(store.current == nil)
            Button(zh ? "导入备份…" : "Import backup…") { store.load(csv: false) }
            Button(zh ? "撤销上次更改…" : "Undo last change…") { confirm = true }
        }
        Divider()
        if let current = store.current {
            Text(current.name).font(.headline)
            Text(
                zh
                    ? "导入 UTF-8 CSV，至少含 title 列。指标数据使用 metric,date,value。完整迁移请使用 JSON。"
                    : "Import a UTF-8 CSV with a title column. Use metric,date,value for metric readings. Choose JSON for full fidelity."
            ).foregroundStyle(.secondary)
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
            TextField(zh ? "产品名称" : "Product name", text: $product.name).controlSize(.large)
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
                }.keyboardShortcut(.defaultAction).disabled(product.name.trimmed.isEmpty)
            }
        }.padding(24).frame(width: 500).onAppear { if edit, let current = store.current { product = current } }
            .alert(zh ? "删除当前产品和全部记录？" : "Delete this product and all its items?", isPresented: $confirm) {
                Button(zh ? "取消" : "Cancel", role: .cancel) {}
                Button(zh ? "删除" : "Delete", role: .destructive) { if store.removeCurrent() { store.panel = nil } }
            } message: {
                Text(product.name + " · " + String(product.items.count) + (zh ? " 条记录" : " items"))
            }
    }
}
