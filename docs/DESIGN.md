# Planstrand · Workspace for Product Managers

**主线 · 产品经理工作台**

From request to release.　从需求到交付，一条主线。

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

**Planstrand** pairs the plan with the thread of evidence behind it. **主线** is what a product manager follows when a release review starts with “Which customer asked for this?” Version 1.2.0 uses a blue folded ribbon to form the letter P. On the welcome screen, the ribbon has room to unfold. In a busy workspace the smaller mark sits beside the product name and description.

Use **Planstrand · Workspace for Product Managers** in English and **主线 · 产品经理工作台** in Simplified Chinese. The [native identity](../Sources/Roadsprig/Identity.swift) pairs the localized name with its descriptor. The [artwork](../Sources/Roadsprig/Artwork/) and [vector marks](../assets/brand/) share the same fold.

The light palette combines deep ink, paper and a cool gray sidebar. Blue marks primary actions and selections. Amber flags risks. The dark palette adapts the surfaces and text separately. Use system type, tabular figures and short labels that leave room for Chinese and English product names. Show dates, counts and charts only when the user has relevant records.

### Interaction

- **Find a starting point.** Offer a blank product or an editable sample. Today pairs a work queue with upcoming releases and customer feedback. The product switcher keeps records separate. Settings and data tools live in the sidebar footer.
- **Choose a view for the decision.** Compare competitors side by side, sort RICE estimates, place milestones in Now / Next / Later and move tasks on a board. Give drag actions a menu equivalent. Keep acceptance checks editable before creating tasks.
- **Trace the reasoning.** Every saved link goes both ways. **Trace links** (⇧⌘L) follows a shortest path between two records in the same product. A release brief answers a broader question by grouping evidence, decisions, specs, delivery, outcomes and follow-up around one milestone. Links describe how work is related. Assess the impact separately.
- **Protect drafts.** ⌘K searches records and actions. ⌘N creates an item in context. Make saving, canceling, restoring a previous version and confirming deletion explicit.
- **Write for each audience.** One shared model and UI support independently written templates, examples and language choices. An English request for comments asks for alternatives and a response deadline. A Chinese PRD prompts reviewers to check event tracking and rollback. Switching the interface preserves saved records.
- **Work locally.** SwiftUI and AppKit on macOS 14+, SQLite transactions, JSON backups, Markdown and CSV exports. Optional model requests show their inputs before sending and use a Keychain credential per endpoint.

## 中文设计说明

产品经理准备评审时，常常要把几件事讲清楚。谁遇到了什么问题？为什么优先做这个方案？上线后看哪个指标？「主线」指的就是串起这些问题的依据。从一条客服工单出发，可以沿着需求、里程碑或文档找到指标，也可以倒过来，从指标找到当时的工单。

1.2.0 版采用蓝色折带组成的 P 形图标。欢迎页展开折带，工作台将标志放在顶部工具栏，给标题、表格和长文档留出空间。中文使用「主线 · 产品经理工作台」，英文使用「Planstrand · Workspace for Product Managers」。选中项和主要操作用蓝色，风险提示用琥珀色。

- 查两条记录之间的关系，用「主线追踪」。准备发布评审，用「发布简报」集中检查依据、范围、进度和结果。关联可以帮助回溯决策，效果仍需结合实际数据验证。
- 中英文共用同一套界面和数据结构。示例、模板和提示语按工作习惯分别编写。中文评审关心异常流程、埋点、灰度和回滚，英文征求意见稿需要写清待定事项、备选方案和反馈期限。两套模板在任一界面都可用。
- 前面的调研引用了公开产品资料，设计判断仍需结合实际使用验证。

## Earlier identity · 旧版标志

Roadsprig (路芽), the name used in versions 1.0 and 1.1, combined a roadmap with a growing sprig. Its white stem and lime leaf appeared on evergreen with the line “Trace every release back to a customer need.” The repository and compatibility identifiers retain the old name.

路芽（Roadsprig）是 1.0 和 1.1 版的名称。旧标志为深绿色底上的白色枝干与嫩绿叶片，标语为「让每次上线，都有用户需求可追溯。」仓库地址、产品库目录及部分兼容标识保留旧名。
