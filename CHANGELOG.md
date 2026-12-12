# Changelog · 更新日志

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
