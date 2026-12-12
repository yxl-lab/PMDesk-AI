# Verification · 回归记录

Local reference environment for 1.1.0 was macOS 15.7.3 on Apple silicon with Swift 6.1.2. All projects, names, quotes and measurements were synthetic.

## Walkthrough and iteration

The empty-product scenario used Fern Calendar / 青叶日历. A customer missed recurring meetings. A PM turned the report into a backlog item, estimated reach of 900 with impact 2, confidence 75% and 1.5 person-months, checked a RICE score of 900, and drafted a spec with two acceptance criteria. They planned a pilot, created and completed work, logged 97.2% delivery against a 98% target, generated a retrospective, reopened the database and switched language.

| Observation in the local 1.0 build | 1.1 change and verification |
| --- | --- |
| Creating a task from the linked spec left the milestone with zero tasks. | Inherit the single unreleased milestone. Both languages now show one task before any manual linking. Verify multiple and already released choices separately. |
| Acceptance checks needed retyping and hand-linking. | Preview a batch, remove duplicates, link the spec and milestone in one transaction. An invalid link rolls back the entire batch. |
| After the first quote the next step was hard to find. | Today offers a context-aware action for the first backlog item, spec and milestone. Compare the native renders after each save. |
| One metric appeared as an isolated dot. | Label it as the baseline with its date until there are two readings. |

The scenario invokes the app's own commands in a test process and renders native view trees at nine stages per language. Separate AppKit checks interact with the actual editor and board controls. These are internal walkthroughs, not independent usability interviews or a manual tour of every system dialog.

## Local gates

| Command | Evidence |
| --- | --- |
| ./scripts/test.sh --ui | Passed Swift compilation, 274 core assertions, 44 CSV checks, 41 AI checks, task extraction, rollback, 23 templates per language and localized number entry. |
| Editor and planning checks within that command | Saved and reopened a Unicode edit, preserved history, followed links, opened nested AI and history sheets, tested board actions, drag payload handlers and RICE sorting. Rendered four planning views in three sizes per language. |
| Rendering and journey suites | 37 sample and settings renders plus 18 walkthrough renders. Checked representative light, dark, compact, editor, planning and brief views visually. Verified unchanged records after switching languages and reopening local storage. |
| ./scripts/build.sh --universal | Created an arm64 and x86_64 application and disk image. Validated ad hoc code signature and image integrity. |
| ./scripts/check-package.sh --launch | Mounted the DMG read-only, compared the copied bundle to the original, verified both CPU slices, launched twice in a temporary home and checked SQLite integrity after each launch. |

One optimized 1,000-item mixed-language run took about 13 ms to save a single edit after incremental search index reuse. Earlier full reindexing took about 505 ms on the same host. These measurements describe one fixture, not a performance guarantee.

## Coverage limits

Only Apple silicon was used for runtime testing. The Intel slice was cross-compiled and verified structurally. AI tests used a local HTTP fixture. They did not use a paid provider, modify personal Keychain entries, or confirm a particular cloud model ID. System-level drag gestures, Finder download quarantine and Gatekeeper behavior on another Mac need separate verification. No Developer ID signature or notarization is included.

## 中文摘要

在 Apple 芯片 Mac 上，从空白日历产品开始，以循环会议提醒为例，走完反馈、优先级、PRD、试点、交付、指标、复盘、重启和语言切换。首版里从 PRD 创建的任务没有计入里程碑，第二版已修复并加上双语断言。还增加了验收清单批量拆分、重复过滤、初次使用的下一步提示和指标基线说明。

流程测试通过应用内命令和原生窗口渲染完成，编辑器与看板另有交互回归。已从安装镜像复制应用并在隔离目录启动两次，检查数据库完整性。未在 Intel 真机运行，未接入付费模型，未进行外部用户访谈。安装包使用临时签名，尚未公证。
