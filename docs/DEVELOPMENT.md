# PMDesk AI development · 本地开发

## Run and build

Use macOS 14 or later, an up-to-date Apple Command Line Tools installation or Xcode, and Python 3 for the loopback test. The package uses Swift 5 language mode and has no external Swift dependencies.

The SwiftPM target and executable are named `PMDeskAI`. The source lives in `Sources/PMDeskAI/`. Run these commands from the root of [yxl-lab/PMDesk-AI](https://github.com/yxl-lab/PMDesk-AI).

~~~sh
swift run PMDeskAI
./scripts/test.sh
./scripts/build.sh
./scripts/build.sh --universal
~~~

**Before launching a development build**, back up the library as JSON and quit the installed app. An ordinary `swift run` uses the current Mac account’s library. Use a separate test account for experiments with the schema.

Open `Package.swift` in Xcode if you prefer its debugger. The first packaging command uses SwiftPM for the host architecture. The second compiles the same sources twice, combines arm64 and x86_64, checks both slices, then builds an ad hoc signed bundle and a verified disk image. For 1.2.1, the universal command produces `dist/PMDesk AI.app`, `dist/PMDesk-AI-1.2.1-universal.dmg` and the corresponding `.sha256` file. The scripts do not install anything. A paid developer account is unnecessary for local development. Public Developer ID signing and notarization are separate steps outside this build.

## Upgrade compatibility

PMDesk AI 1.2.1 shares the following identifiers with Planstrand 1.2.0 and Roadsprig 1.1.0. Keep them stable across builds so an upgrade can reuse the existing library, settings and credentials. Back up your work and quit the previous version before launching a new build.

| Purpose | Existing identifier |
| --- | --- |
| Library | `~/Library/Application Support/Roadsprig/Library.sqlite` |
| Bundle ID | `io.github.yxl-lab.Roadsprig` |
| Model configuration in preferences | `roadsprig.ai.configuration.v1` |
| Keychain service | `Roadsprig AI`, with the full endpoint as account |

A same-account upgrade opens the library in place. JSON import creates new product copies and excludes credentials. See the [upgrade guide](GUIDE.md#install-or-upgrade).

## Verify

- Run `./scripts/test.sh` to build the app and run the core, link traversal, CSV, task extraction, loopback AI and editor suites. These executable Swift tests work with Command Line Tools alone. There is no XCTest dependency. The Python fixture binds to a temporary loopback port. It uses fake credentials.
- In a logged-in desktop session with at least 1050 × 732 available points, run `./scripts/test.sh --ui`. It also exercises native sheets, board handlers, Trace links endpoint selection and navigation, then renders both languages. Temporary databases and isolated preferences keep test cases separate from personal projects.
- `./scripts/render.sh` exports sample-only NSHostingView renders to .build/screens. The captures show the application's content area without macOS window chrome. Dates are relative to the run date.
- Use `xcrun swift-format format -i -r Sources Tests` to apply the repository style. The localized name, category and tagline live in [Brand.swift](../Sources/PMDeskAI/Brand.swift). [Identity.swift](../Sources/PMDeskAI/Identity.swift) defines the color palette and the arrangement of the mark, name and category. SwiftPM copies `Sources/PMDeskAI/Artwork/` as a resource. The packaged app needs `PMDeskIcon.png`, `Strand.jpg`, `AppIcon.icns` and localized `InfoPlist.strings` files for `en` and `zh-Hans`. Check the icon and folded ribbon in a packaged build as well as in a checkout.
- GitHub Actions runs the noninteractive tests and builds a universal disk image. Pushes and pull requests only build and test. To publish a future release from the upstream repository, prepare releases/vX.Y.Z.md matching Info.plist. Select the macOS workflow on main, choose Run workflow and enable the publishing option. Only that explicit run can publish after tests, checksum and disk image verification succeed. An existing release cannot be overwritten. Alternatively a maintainer can publish the exact local artifact after validation with scripts/check-package.sh --launch. Never add credentials to a workflow, local configuration file or test fixture.

Use `./scripts/journey.sh` to render the nine phases of a fresh product in both languages. After packaging the universal build, `./scripts/check-package.sh --launch` mounts it read-only, copies the bundle to a temporary folder, validates both slices and performs two launches in an isolated home. Run it on a logged-in Mac.

## Structure

| Files in Sources/PMDeskAI | Responsibility |
| --- | --- |
| App, Workspace, Brand, Identity, Preferences | Single SwiftUI window, menus, brand, theme, product selection and onboarding |
| Today, Collections, Planning | Queues, command palette, discovery, prioritization, release planning, board and charts |
| Editor*, Templates | AppKit text input, Markdown preview, user flows, metadata inspector, history and bilingual writing prompts |
| TaskBreakdown | Acceptance-list parsing, editable preview and duplicate detection |
| LinkPath, LinkExplorer | Breadth-first search within a product, endpoint selection and copying titles |
| ReleaseBrief, TraceView | Cycle-safe traversal of linked evidence and local Markdown export |
| Model, Library, Store, Sample | Value types, SQLite transactions, product-scoped search and example workspaces |
| CSV, AI* | Portable interchange, Keychain and opt-in model requests |

A user action mutates a copy of the library. Before committing, validation rejects invalid IDs, out-of-product links, one-way edges, invalid estimates and incompatible schema versions. SQLite stores the current and previous generation as versioned JSON blobs. A write requires the previously read generation, so a second running copy must reopen after a conflict. The active library and its search index fit in memory. A save rewrites the library, so measure larger datasets before using it for large-scale archives. The JSON date representation is seconds since the Unix epoch. Back up before changing schemas and ship a reader or migration for earlier releases.

Interface copy is paired at the point of use, with shared model labels, template collections and independent AI language choices. System-owned menus and panels may continue to follow the Mac language. No automatic translation touches saved content.

## 中文开发说明

在 macOS 14 或以上版本安装 Apple 命令行工具或 Xcode。应用代码位于 `Sources/PMDeskAI/`。在 `yxl-lab/PMDesk-AI` 仓库根目录运行 `swift run PMDeskAI` 即可启动。开发版默认也会打开当前 Mac 用户的产品库。运行前先导出 JSON 备份，退出旧版及已安装的应用，切勿同时运行。测试存储变更时请使用独立账户与虚构数据。

从主线 1.2.0 或路芽 1.1.0 升级到 PMDesk AI 1.2.1 时，请保留上表中的产品库路径、Bundle ID、模型设置键名和钥匙串服务名。使用同一账户可直接打开原库。导入 JSON 会创建产品副本，不会恢复模型密钥。

运行文首命令可以执行测试、构建本机版或双架构版。测试所用的 Python 3 模拟服务仅监听回环地址。无第三方 Swift 依赖。界面回归需要已登录的桌面环境，输出位于 .build/screens。构建产物位于 `dist/`，脚本不会安装应用，也不包含 Developer ID 签名或公证。

应用在内存中维护产品库和搜索索引。保存前检查关联、版本和评分数据，通过 SQLite 事务写入当前快照，并保留上一份。两个进程同时打开同一数据时，较旧的进程会被阻止覆盖新数据。修改存储结构请先备份，兼容旧版读取或提供迁移工具。界面共享一套代码，系统菜单和原生面板可能沿用 macOS 语言。

## Product website · 产品官网

GitHub Pages serves [English](https://yxl-lab.github.io/PMDesk-AI/) and [Simplified Chinese](https://yxl-lab.github.io/PMDesk-AI/zh/) from `docs/` on `main`. Edit the shared layout in `website/page.html` and the paired English and Simplified Chinese copy in `website/build.py`. The version and asset URLs follow Info.plist. Keep the HTML files in sync when releasing a new version and confirm that its universal DMG and .sha256 file are public. No external fonts, analytics, application data or API keys are required.

~~~sh
python3 website/build.py
python3 website/build.py --check
node --check docs/site.js
python3 -m http.server 9186 --bind 127.0.0.1 -d docs
~~~

Preview both http://127.0.0.1:9186/ and http://127.0.0.1:9186/zh/. Check the language switch, mobile menu, workflow, screenshot viewer, FAQ, download and checksum links. Preserve `#workflow`, `#trace`, `#features`, `#install` and `#faq` in both languages. Use fictional workspaces in screenshots.

官网源码在 `website/`，GitHub Pages 从 `main` 分支的 `docs/` 目录发布。两种语言共用模板、样式和脚本。更新版本或修改文案后，用以上命令重新生成并核对页面，连同中英文首页一起提交。更新应用截图时请使用示例产品，避免带入个人数据。
