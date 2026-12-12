# Roadsprig · 路芽

## Who opens the app, and why?

An individual product manager or founder owns multiple products and has a Mac and a folder full of notes. At the start of the day, they need to spot a late deliverable and find the decision behind it. During discovery, they need to separate quotes from assumptions. At planning time they need to weigh reach against effort, explain a cut, and draft a brief. After a release, they need to compare an outcome to a target and record the next experiment.

The first release should let one person run that loop without signing in. Every screen needs a next action. Every item needs a way back to its sources. Local files must remain portable. Live collaboration and automatic collection from third-party trackers are outside the initial design.

### Desk research

| Reference | Design choice |
| --- | --- |
| [Productboard](https://www.productboard.com/product/insights/) and [Linear](https://linear.app/docs/customer-requests) | Keep the original quote, source and segment. Create a linked backlog item or attach feedback to existing work. |
| [Dovetail](https://dovetail.com/changelog/note-sidebar/) | Keep interpretation in a linked note. Make evidence visible while reviewing a decision. |
| [Intercom](https://www.intercom.com/blog/rice-simple-prioritization-for-product-managers) | Quarterly reach × impact × confidence as a fraction ÷ person-months. Explain the estimate and allow a deliberate override via a decision. |
| [Atlassian](https://www.atlassian.com/software/confluence/templates/product-requirements) and [PingCode](https://docs.pingcode.com/insights/yygcyxk5xb4pv8g9k6kl8uvr) | Include scope, success criteria and open questions. Support different review habits and explicit release checks. |

These are design hypotheses drawn from public product documentation. Validate with product managers before drawing conclusions about usage.

## Identity and interaction

Roadsprig combines a roadmap with a growing sprig. 路芽 captures the same idea. “Trace every release back to a customer need.” “让每次上线，都有用户需求可追溯。” A branching white stem with a fresh lime leaf on evergreen identifies the app. A soft neutral sidebar, paper surfaces, deep ink and a single teal action color keep long work sessions quiet. Amber marks risk. Use SF Pro and PingFang at system sizes, tabular figures and restrained symbols. Use actual dates, progress, counts and charts throughout. Avoid decorative dashboard data.

- A resizable sidebar groups Today, feedback, research, competitors, backlog, roadmap, delivery, outcomes and a library of specs, designs, decisions and meetings. The workspace switcher isolates products. The footer leads to preferences and data tools.
- Today pairs a dated work queue with release progress and customer signals. A shortcut opens any record. Discovery lists show source and tags. Planning uses sortable scores and time horizons. Delivery uses a board. Outcome cards show readings against a target. The library offers a Markdown writing surface with revision history. A related-work panel links the cycle together.
- The first run offers a realistic sample and an empty workspace. Cmd-K searches records and actions. Cmd-N creates in context. Explicit save, cancel, restore and confirmation for deletion. Keyboard and pointer routes for moving work.
- One data model and component tree. Language can follow the Mac or be overridden. Maintain parallel editorial copy, independently selectable template languages, separate examples, regional formats and an AI output preference. Changing language must never rewrite a record.
- SwiftUI and AppKit on macOS 14+. Local transactional storage, recoverable backups, JSON/Markdown/CSV interchange. Optional direct model requests with explicit input preview, a per-endpoint Keychain secret and no silent upload.
