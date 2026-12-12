# Development · 本地开发

## Run and build

Use macOS 14 or later, an up-to-date Apple Command Line Tools installation or Xcode, and Python 3 for the loopback test. The reference build uses Swift 6.1.2 in Swift 5 language mode with the macOS 15.5 SDK. Swift Package Manager has no external dependencies to resolve.

~~~sh
swift run Roadsprig
./scripts/test.sh
./scripts/build.sh
./scripts/build.sh --universal
~~~

Open Package.swift in Xcode if you prefer its debugger. The first packaging command uses SwiftPM for the host architecture. The second compiles the same sources twice, combines arm64 and x86_64, checks both slices, then builds an ad hoc signed bundle and a verified disk image. Find the app, DMG and SHA-256 file in the ignored dist directory. The scripts do not install anything. A paid developer account is unnecessary for local development. Public Developer ID signing and notarization are separate steps outside this build.

## Verify

- Run **./scripts/test.sh** to build the app and run the core, CSV, task extraction, loopback AI and editor suites. These executable Swift tests work with Command Line Tools alone. There is no XCTest dependency. The Python fixture binds to a temporary loopback port. It uses fake credentials.
- In a logged-in desktop session with at least 1050 × 732 available points, run **./scripts/test.sh --ui**. It also exercises native sheets, board handlers and navigation, then renders both languages. Temporary databases and isolated preferences keep test cases separate from personal projects.
- **./scripts/render.sh** exports sample-only NSHostingView renders to .build/screens. The captures show the application's content area without macOS window chrome. Dates are relative to the run date.
- Use **xcrun swift-format format -i -r Sources Tests** to apply the repository style. Icon source lives in scripts/Icon.swift and Sources/Roadsprig/Identity.swift. To regenerate resources, compile those together with swiftc -parse-as-library, pass an empty AppIcon.iconset directory to the result and use iconutil -c icns on that directory.
- GitHub Actions runs the noninteractive tests and builds a universal disk image. Pushes and pull requests only build and test. To publish a future release from the upstream repository, prepare releases/vX.Y.Z.md matching Info.plist. Select the macOS workflow on main, choose Run workflow and enable the publishing option. Only that explicit run can publish after tests, checksum and disk image verification succeed. An existing release cannot be overwritten. Alternatively a maintainer can publish the exact local artifact after validation with scripts/check-package.sh --launch. Never add credentials to a workflow, local configuration file or test fixture.

Use **./scripts/journey.sh** to render the nine phases of a fresh product in both languages. After packaging the universal build, **./scripts/check-package.sh --launch** mounts it read-only, copies the bundle to a temporary folder, validates both slices and performs two launches in an isolated home. Run it on a logged-in Mac.

## Structure

| Files in Sources/Roadsprig | Responsibility |
| --- | --- |
| App, Workspace, Identity, Preferences | Single SwiftUI window, menus, theme, product selection and onboarding |
| Today, Collections, Planning | Queues, command palette, discovery, prioritization, release planning, board and charts |
| Editor*, Templates | AppKit text input, Markdown preview, user flows, metadata inspector, history and bilingual writing prompts |
| TaskBreakdown | Acceptance-list parsing, editable preview and duplicate detection |
| ReleaseBrief, TraceView | Cycle-safe traversal of linked evidence and local Markdown export |
| Model, Library, Store, Sample | Value types, SQLite transactions, product-scoped search and example workspaces |
| CSV, AI* | Portable interchange, Keychain and opt-in model requests |

A user action mutates a copy of the library. Before committing, validation rejects invalid IDs, out-of-product links, one-way edges, invalid estimates and incompatible schema versions. SQLite stores the current and previous generation as versioned JSON blobs. A write requires the previously read generation, so a second running copy must reopen after a conflict. The active library and its search index fit in memory. A save rewrites the library, so measure larger datasets before using it for large-scale archives. The JSON date representation is seconds since the Unix epoch. Back up before changing schemas and ship a reader or migration for earlier releases.

Interface copy is paired at the point of use, with shared model labels, template collections and independent AI language choices. System-owned menus and panels may continue to follow the Mac language. No automatic translation touches saved content.

## 中文开发说明

在 macOS 14 或以上版本安装 Apple 命令行工具或 Xcode。运行上面的命令即可启动应用、执行测试、构建本机版或双架构版。测试所用的 Python 3 模拟服务仅监听回环地址。无第三方 Swift 依赖。界面回归需要已登录的桌面环境，输出位于 .build/screens。构建脚本只在 dist 中生成文件，不安装应用，不包含 Developer ID 签名或公证。

应用在内存中维护产品库和搜索索引。保存前检查关联、版本和评分数据，通过 SQLite 事务写入当前快照，并保留上一份。两个进程同时打开同一数据时，较旧的进程会被阻止覆盖新数据。修改存储结构请先备份，兼容旧版读取或提供迁移工具。界面共享一套代码，系统菜单和原生面板可能沿用 macOS 语言。

## Product website · 产品官网

GitHub Pages serves the static site from the docs folder on main. Edit the shared layout in website/page.html and the paired English and Simplified Chinese copy in website/build.py. The version and asset URLs follow Info.plist. Keep the HTML files in sync when releasing a new version and confirm that its universal DMG and .sha256 file are public. No external fonts, analytics, application data or API keys are required.

~~~sh
python3 website/build.py
python3 website/build.py --check
node --check docs/site.js
python3 -m http.server 9186 --bind 127.0.0.1 -d docs
~~~

Preview both http://127.0.0.1:9186/ and http://127.0.0.1:9186/zh/. Check the language switch, mobile menu, all five workflow steps, screenshot viewer, FAQ, download and checksum links. The app screenshots show the fictional sample workspaces. The alpine illustration was created with OpenAI image generation for this site.

官网由 GitHub Pages 从 main 分支的 docs 目录发布。两种语言共用模板、样式和脚本。更新版本或修改文案后，用以上命令重新生成并核对页面，连同中英文首页一起提交。更新应用截图时请使用示例产品，避免带入个人数据。
