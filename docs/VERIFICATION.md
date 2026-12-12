# PMDesk AI verification · 回归记录

## PMDesk AI 1.2.1 · Brand and compatibility / 品牌和兼容性

Local checks used macOS 15.7.3 on Apple silicon, Swift 6.1.2 and fictional products.

- The English and Simplified Chinese names, descriptors and welcome copy were reviewed in native renders. Checked the compact 960 × 640 workspace and both appearance modes. The command palette and toolbar use **Trace links** and **关联追踪**.
- The library suite passed 298 checks, including reopening a legacy SQLite fixture, editing it and restoring its prior revision. All 49 CSV checks, 47 simulated AI checks, duplicate task detection, rollback, 23 templates per language and native editor tests passed. Tests used a loopback endpoint with fake credentials.
- Both website languages were exercised in 10 Chromium and 6 WebKit configurations. Tested navigation, screenshot previews, the tour and installation help. Also checked language switching and the copy button in Chromium. The [site check](../website/build.py) verifies the generated HTML, sitemap, local files, download URLs and consistency with the Mac title, share metadata and both READMEs.
- Native AppKit checks passed 24 planning renders and 12 Trace links combinations across both languages and appearances. Checked endpoint selection, reversal and opening the linked records.
- Verified the universal disk image, SHA-256 file, ad hoc signature, both CPU slices and both localized display names. The mounted copy launched twice in an isolated home and passed SQLite integrity checks. Intel hardware was not tested. The release has no Developer ID signature or Apple notarization.
- The app retains the existing [library and credential identifiers](DEVELOPMENT.md#upgrade-compatibility). No personal library, live provider or actual Keychain credential was used for testing.

本轮用虚构数据验证了旧库恢复、CSV 往返、任务拆分、双语模板与编辑器。对照应用、官网、README 和分享卡片核对了品牌与副标题。双语官网在 Chromium 和 WebKit 中通过 16 组测试。已检查通用安装包的双架构与两种语言的显示名称，并从磁盘映像拷贝后在隔离环境中启动两次。未在 Intel 实机运行。

## Planstrand 1.2.0 · Historical results / 主线历史记录

The reference Mac ran macOS 15.7.3 on Apple silicon with Swift 6.1.2. Tests used synthetic projects, temporary databases and isolated preferences.

| Area | What passed |
| --- | --- |
| Library and interchange | 298 core checks and 49 CSV checks. The [1.1.0 fixture](../Tests/Core/Fixtures/library-v1.1.0.json) was written with the earlier encoder. Opening its SQLite generation, editing, restarting, exporting and restoring preserved the product selection, links, history, metrics and language preferences. Tested a separate legacy CSV. |
| Trace links | Both sample products yielded a four-record path from feedback to a metric. Covered reverse traversal, equal-length paths, cycles, missing IDs, disconnected records, an empty product and a chain of 2,000 records. AppKit exercised 12 combinations of language, appearance and link state. Checked the palette action, shortcut registration, endpoint search, exclusion of the other endpoint, reversal and opening path records. |
| Native interface | Checked welcome actions in a 960 × 640 window. The editor suite covered draft protection, history and linked sheets. Planning checks exercised RICE sorting, task creation, board drops and navigation across 24 renders. Validated all 23 templates per language and the task preview, duplicate handling and rollback. |
| Full workflow | 44 native view renders plus nine stages per language starting from an empty product. Captured feedback, scored an idea, wrote a spec, linked a milestone, completed a task, logged a measurement and saved a retrospective. Reopened the library and changed the language, preserving saved content. |
| AI | 47 checks with synthetic inputs and a loopback HTTP fixture. Verified the preference key and Keychain query attributes against 1.1.0. No personal credentials were read and no live provider was contacted. |
| Website | Validated generated pages, scripts, section links, local assets and versioned download targets. Tested 10 Chromium and 6 WebKit language and viewport combinations from 320 to 1,440 pixels wide. Covered navigation, screenshot previews, workflow steps and installation help. Chromium checks included clipboard and language switching. |
| Packaging | Built a universal DMG. Verified SHA-256, disk image integrity, the copied bundle, ad hoc signature, arm64 and x86_64 slices, artwork and localized resources. Launched twice in an isolated home and checked SQLite integrity after each launch. |

These are internal checks. The Intel slice was inspected without running it on Intel hardware. The release has no Developer ID signature or Apple notarization. See [development](DEVELOPMENT.md#verify) for commands and [upgrade compatibility](DEVELOPMENT.md#upgrade-compatibility) for retained identifiers.

主线 1.2.0 在 Apple 芯片 Mac 上完成本地验证。使用路芽 1.1.0 生成的虚构数据，检查旧库打开、编辑、重启、备份和恢复。中英文均从空白产品走到上线复盘，切换语言后原文和关联保持不变。原生点击测试发现，欢迎页右侧的装饰图会截获左侧按钮的点击。关闭装饰图的点击响应后，已重新验证新建产品和打开示例。官网在两种浏览器引擎中检查了 16 组语言与屏幕宽度组合。模型测试使用本机模拟服务，未调用真实密钥。安装包已检查双架构，并在隔离环境中启动两次，尚未在 Intel 实机运行。

## Roadsprig 1.1.0 · Historical results / 路芽历史记录

Local reference environment for 1.1.0 was macOS 15.7.3 on Apple silicon with Swift 6.1.2. All projects, names, quotes and measurements were synthetic.

### Walkthrough and iteration

The empty-product scenario used Fern Calendar / 青叶日历. A customer missed recurring meetings. A PM turned the report into a backlog item, estimated reach of 900 with impact 2, confidence 75% and 1.5 person-months, checked a RICE score of 900, and drafted a spec with two acceptance criteria. They planned a pilot, created and completed work, logged 97.2% delivery against a 98% target, generated a retrospective, reopened the database and switched language.

| Observation in the local 1.0 build | 1.1 change and verification |
| --- | --- |
| Creating a task from the linked spec left the milestone with zero tasks. | Inherit the single unreleased milestone. Both languages now show one task before any manual linking. Verify multiple and already released choices separately. |
| Acceptance checks needed retyping and hand-linking. | Preview a batch, remove duplicates, link the spec and milestone in one transaction. An invalid link rolls back the entire batch. |
| After the first quote the next step was hard to find. | Today offers a context-aware action for the first backlog item, spec and milestone. Compare the native renders after each save. |
| One metric appeared as an isolated dot. | Label it as the baseline with its date until there are two readings. |

The scenario invokes the app's own commands in a test process and renders native view trees at nine stages per language. Separate AppKit checks interact with the actual editor and board controls. These are internal walkthroughs, not independent usability interviews or a manual tour of every system dialog.

### Local gates

| Command | Evidence |
| --- | --- |
| ./scripts/test.sh --ui | Passed Swift compilation, 274 core assertions, 44 CSV checks, 41 AI checks, task extraction, rollback, 23 templates per language and localized number entry. |
| Editor and planning checks within that command | Saved and reopened a Unicode edit, preserved history, followed links, opened nested AI and history sheets, tested board actions, drag payload handlers and RICE sorting. Rendered four planning views in three sizes per language. |
| Rendering and journey suites | 37 sample and settings renders plus 18 walkthrough renders. Checked representative light, dark, compact, editor, planning and brief views visually. Verified unchanged records after switching languages and reopening local storage. |
| ./scripts/build.sh --universal | Created an arm64 and x86_64 application and disk image. Validated ad hoc code signature and image integrity. |
| ./scripts/check-package.sh --launch | Mounted the DMG read-only, compared the copied bundle to the original, verified both CPU slices, launched twice in a temporary home and checked SQLite integrity after each launch. |

One optimized 1,000-item mixed-language run took about 13 ms to save a single edit after incremental search index reuse. Earlier full reindexing took about 505 ms on the same host. These measurements describe one fixture, not a performance guarantee.

### Coverage limits

Only Apple silicon was used for runtime testing. The Intel slice was cross-compiled and verified structurally. AI tests used a local HTTP fixture. They did not use a paid provider, modify personal Keychain entries, or confirm a particular cloud model ID. System-level drag gestures, Finder download quarantine and Gatekeeper behavior on another Mac need separate verification. No Developer ID signature or notarization is included.

### 路芽 1.1.0 中文摘要

在 Apple 芯片 Mac 上，从空白日历产品开始，以循环会议提醒为例，走完反馈、优先级、PRD、试点、交付、指标、复盘、重启和语言切换。首版里从 PRD 创建的任务没有计入里程碑，第二版已修复并加上双语断言。还增加了验收清单批量拆分、重复过滤、初次使用的下一步提示和指标基线说明。

流程测试通过应用内命令和原生窗口渲染完成，编辑器与看板另有交互回归。已从安装镜像复制应用并在隔离目录启动两次，检查数据库完整性。未在 Intel 真机运行，未接入付费模型，未进行外部用户访谈。安装包使用临时签名，尚未公证。
