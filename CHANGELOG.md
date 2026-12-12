# Changelog · 更新日志

## 1.2.1 · PMDesk AI ｜ 产品经理工作台

- PMDesk AI now pairs its name with **Workspace for Product Managers** in the app, on the [website](https://yxl-lab.github.io/PMDesk-AI/) and in the guides. The Mac installer, export filenames, screenshots and link previews use the new name.
- Trace links keeps its shortcut **⇧⌘L**. The Chinese label is now **关联追踪**.
- The existing library, preferences and Keychain identifiers are unchanged. Save your work, export a backup and quit the previous version before starting PMDesk AI. [Upgrade guide](docs/GUIDE.md#install-or-upgrade)

PMDesk AI（产品桌面）启用「产品经理工作台」副标题，统一了应用、[中英文官网](https://yxl-lab.github.io/PMDesk-AI/zh/)、导出文件、文档与安装包的名称和视觉。「主线追踪」更名为「关联追踪」，快捷键保持不变。升级前请备份并退出旧版，使用原 Mac 账户即可接着使用现有产品库。[查看升级说明](docs/GUIDE.zh-CN.md#安装或升级)

## 1.2.0 · Planstrand / 主线

- Roadsprig is now **Planstrand · Workspace for Product Managers**. A folded blue ribbon ties together the Mac icon, welcome screen, Today, light and dark themes and the [bilingual website](https://yxl-lab.github.io/PMDesk-AI/).
- Press **⇧⌘L** for **Trace links**. Search two records, trace a shortest path between them, reverse the search, open the evidence or copy a list of record titles and types. Everything runs locally.
- Existing libraries, preferences and Keychain identifiers stay in place. Save your work, export a backup and quit Roadsprig before starting Planstrand. [Upgrade instructions](docs/GUIDE.md#install-or-upgrade)

路芽更名为 **主线 · 产品经理工作台**。Mac 图标、欢迎页、今日页和[中英文官网](https://yxl-lab.github.io/PMDesk-AI/zh/)统一采用蓝色折带。按 **⇧⌘L** 打开「主线追踪」，从反馈查到里程碑和指标，或反向追溯决策依据。升级前请保存草稿、导出备份并退出路芽，主线会沿用原产品库。[升级说明](docs/GUIDE.zh-CN.md#安装或升级)

## 1.1.0 · First public build

- Plan tasks from an existing spec. Review extracted acceptance criteria, choose a milestone and sprint, and add tasks together. Existing titles are skipped.
- A single task created from a spec inherits its only unreleased milestone, so progress reflects the work. Multiple choices stay explicit.
- Today now suggests the next step for a new product and labels the first metric reading as a baseline. New items confirm where they were saved.
- Added a bilingual journey regression that starts with an empty product and reopens a saved retrospective.

第二轮体验优化让 PRD 的验收清单可以批量转成任务。新任务可继承唯一未发布的里程碑，避免看板已有任务、发布进度仍为空。新建产品后，今日页会提示下一步。指标只有一条读数时，会标明这是首条记录。

## 1.0.0 · Local baseline

Roadsprig is a local-first macOS workspace for product managers. Follow a customer request through a release, then compare the outcome with your target.

- Separate product workspaces, Today, command search and Pinyin matching.
- Feedback, interviews, competitor comparison, RICE ranking, milestone horizons and sprint boards.
- Markdown documents, two-way links, revision history, user flows, decisions and meeting notes.
- Metric charts, release briefs and linked retrospectives.
- English and Simplified Chinese interfaces, independently selectable templates, examples and AI writing tasks.
- Local SQLite storage, JSON backups, CSV interchange, optional OpenAI-compatible services and local Ollama.

**Installation** requires macOS 14 or later. The universal disk image includes Apple silicon and Intel executables. It is ad hoc signed and has no Apple notarization. Review the installation notes in the README before opening it. The application has no hosted backend or multi-user sync.

## 中文说明

路芽首版支持独立产品空间、今日工作台、拼音搜索和双向关联。可从反馈与访谈提炼需求，按 RICE 排序，编写 PRD，拆分迭代，查看关键指标并生成发布简报及复盘草稿。内置中英文界面和两套工作模板，模型接入可选。JSON 用于完整备份，CSV 用于数据交换。

适用于 macOS 14 及以上版本。通用安装包包含 Apple 芯片与 Intel 两种架构，使用临时签名，未通过 Apple 公证。请先阅读安装说明。首版供个人本机使用。
