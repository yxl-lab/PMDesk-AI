# PMDesk AI ｜ Workspace for Product Managers

**PMDesk AI ｜ 产品经理工作台**

Your product work, all in one place.　产品经理的一天，从这里开始。

## Who opens the app, and why?

An individual product manager or founder owns multiple products and has a Mac and a folder full of notes. At the start of the day, they need to spot a late deliverable and find the decision behind it. During discovery, they need to separate quotes from assumptions. At planning time they need to weigh reach against effort, explain a cut, and draft a brief. After a release, they need to compare an outcome to a target and record the next experiment.

The first release was designed to let one person run that loop without signing in. Every screen needs a next action. Every item needs a way back to its sources. Local files must remain portable. Live collaboration and automatic collection from third-party trackers are outside the initial design.

### Desk research

| Reference | Design choice |
| --- | --- |
| [Productboard](https://www.productboard.com/product/insights/) and [Linear](https://linear.app/docs/customer-requests) | Keep the original quote, source and segment. Create a linked backlog item or attach feedback to existing work. |
| [Dovetail](https://dovetail.com/changelog/note-sidebar/) | Keep interpretation in a linked note. Make evidence visible while reviewing a decision. |
| [Intercom](https://www.intercom.com/blog/rice-simple-prioritization-for-product-managers) | Quarterly reach × impact × confidence as a fraction ÷ person-months. Explain the estimate and allow a deliberate override via a decision. |
| [Atlassian](https://www.atlassian.com/software/confluence/templates/product-requirements) and [PingCode](https://docs.pingcode.com/insights/yygcyxk5xb4pv8g9k6kl8uvr) | Include scope, success criteria and open questions. Support different review habits and explicit release checks. |

These are design hypotheses drawn from public product documentation. Validate with product managers before drawing conclusions about usage.

## Identity

In **PMDesk AI**, PM stands for product manager. Desk brings the work of the day together, from a customer interview to a release review. AI refers to an optional assistant that works with a model the user chooses. The core workspace runs offline.

Keep the name **PMDesk AI** in both languages. Pair it with **Workspace for Product Managers** in English and **产品经理工作台** in Simplified Chinese. The [brand text](../Sources/PMDeskAI/Brand.swift) and [native layout](../Sources/PMDeskAI/Identity.swift) keep the name and description together on the welcome screen and in the toolbar. The [blue ribbon](../assets/brand/PMDesk.svg) folds into the letter P. The [Mac icon](../Sources/PMDeskAI/Artwork/PMDeskIcon.png) keeps that shape at small sizes.

The light palette combines deep ink, paper and a cool gray sidebar. Blue marks primary actions and selections. Amber flags risks. The dark palette adapts the surfaces and text separately. Use system type, tabular figures and short labels that leave room for Chinese and English product names. Show dates, counts and charts only when the user has relevant records.

### Interaction

- **Find a starting point.** Offer a blank product or an editable sample. Today pairs a work queue with upcoming releases and customer feedback. The product switcher keeps records separate. Settings and data tools live in the sidebar footer.
- **Choose a view for the decision.** Compare competitors side by side, sort RICE estimates, place milestones in Now / Next / Later and move tasks on a board. Give drag actions a menu equivalent. Keep acceptance checks editable before creating tasks.
- **Trace the reasoning.** Every saved link goes both ways. **Trace links** (⇧⌘L) follows a shortest path between two records in the same product. A release brief answers a broader question by grouping evidence, decisions, specs, delivery, outcomes and follow-up around one milestone. Links describe how work is related. Assess the impact separately.
- **Protect drafts.** ⌘K searches records and actions. ⌘N creates an item in context. Make saving, canceling, restoring a previous version and confirming deletion explicit.
- **Write for each audience.** One shared model and UI support independently written templates, examples and language choices. An English request for comments asks for alternatives and a response deadline. A Chinese PRD prompts reviewers to check event tracking and rollback. Switching the interface preserves saved records.
- **Work locally.** SwiftUI and AppKit on macOS 14+, SQLite transactions, JSON backups, Markdown and CSV exports. Optional model requests show their inputs before sending and use a Keychain credential per endpoint.

## 中文设计说明

PMDesk AI 中的 PM 指产品经理，Desk 指每天打开的工作台，AI 指可自行配置模型的产品助手。打开「今日」就能看到新反馈、近期任务和下一次发布。准备评审时，可以从工单查到当时的需求、取舍和上线后的指标，也能从指标倒查工单。日常工作无需联网或配置模型。

中英文都保留 PMDesk AI 这个名称。中文副标题写作「产品经理工作台」，英文写作「Workspace for Product Managers」。蓝色折带组成字母 P，在欢迎页展开，在顶部工具栏里缩小，让出阅读表格和长文档的空间。选中项和主要操作用蓝色，风险提示用琥珀色。

- 查两条记录之间的关系，用「关联追踪」。准备发布评审，用「发布简报」集中检查依据、范围、进度和结果。关联可以帮助回溯决策，效果仍需结合实际数据验证。
- 中英文共用同一套界面和数据结构。示例、模板和提示语按工作习惯分别编写。中文评审关心异常流程、埋点、灰度和回滚，英文征求意见稿需要写清待定事项、备选方案和反馈期限。两套模板在任一界面都可用。
- 前面的调研引用了公开产品资料，设计判断仍需结合实际使用验证。

## Earlier releases · 历史版本

Versions 1.0 and 1.1 shipped as Roadsprig. Version 1.2.0 introduced the blue ribbon under the Planstrand name. PMDesk AI 1.2.1 keeps the ribbon and the existing [library and credential identifiers](DEVELOPMENT.md#upgrade-compatibility).

1.0 和 1.1 版名为路芽，1.2.0 版名为主线，首次采用蓝色折带。PMDesk AI 1.2.1 延续折带标志，同时沿用旧版的产品库目录、偏好设置和钥匙串标识，方便现有用户[原地升级](GUIDE.zh-CN.md#安装或升级)。
