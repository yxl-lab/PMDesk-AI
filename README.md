<p align="center"><a href="https://yxl-lab.github.io/PMDesk-AI/"><img src="assets/logo.png" alt="PMDesk AI" width="100"></a></p>

<h1 align="center">PMDesk AI ｜ Workspace for Product Managers</h1>
<p align="center"><b>Your product work, all in one place.</b></p>
<p align="center">Native macOS · Local SQLite · English &amp; 简体中文 · Optional AI with your own key · MIT</p>
<p align="center"><a href="README.zh-CN.md">简体中文</a> · <a href="https://yxl-lab.github.io/PMDesk-AI/">Website</a> · <a href="https://github.com/yxl-lab/PMDesk-AI/releases/latest">Download</a> · <a href="docs/GUIDE.md">Walkthrough</a> · <a href="docs/AI.md">Connect a model</a> · <a href="CONTRIBUTING.md">Contribute</a></p>

**PMDesk AI** is a native Mac workspace for product managers. Open **Today** to see what’s due, what customers are asking for and how your next release is progressing. When someone asks **“Why are we shipping this?”**, follow the links from the release brief back to the customer’s own words. Work offline or connect your own model for help drafting specs and retrospectives.

![The Today view in PMDesk AI with the next release, first review completion, upcoming work and new feedback](assets/en-today.png)

### Should we open up guest access?

[Take the five-step tour](https://yxl-lab.github.io/PMDesk-AI/#workflow) to follow a customer request from feedback to release review. No installation required.

In the app, choose **Canopy**, the fictional sample product. A client hit a sign-up wall and sent a screenshot instead of leaving feedback on a draft. Is it worth building a guest review flow?

1. Press **⌘K** and search for **Juniper**. Follow the request to its interview notes and backlog item. Change the confidence estimate and see what happens to the RICE score.
2. Open **Product specs → Guest review · Product brief → Plan tasks**. Review the tasks suggested from the acceptance criteria, pick a milestone and sprint tag, then create the tasks. Check the board and the milestone’s updated progress.
3. In **Roadmap**, select **Brief**. Check overdue work and the gap between first review completion (58.4%) and its target (65%). Draft a retrospective. Export the brief to Markdown. Customer quotes are optional.

**Which customer request does this metric track?** Press **⇧⌘L** for **Trace links**. Look for **Reviewers get stuck at sign-up** and **First review completion**. Swap the two to start from the metric. PMDesk AI finds the shortest path between the two records using the links you’ve saved. Open any record along the way to see the evidence. This runs locally without AI.

![Trace a sign-up complaint through a backlog item and milestone to first review completion](assets/en-links.png)

[Follow the full walkthrough](docs/GUIDE.md) or start with a blank product and press **⇧⌘F** to capture your first request.

| Plan tasks from a spec | Follow a release back to evidence |
| --- | --- |
| ![Review extracted tasks and select a milestone](assets/en-tasks-preview.png) | ![The release brief groups evidence, decisions, delivery and outcomes](assets/en-brief.png) |

### What stays connected

[Explore the features](https://yxl-lab.github.io/PMDesk-AI/#features) across 12 types of records.

| Work | Tools |
| --- | --- |
| Discovery | Feedback inbox, research notes, side-by-side competitors, sources, tags and backlinks |
| Prioritization | Sortable quarterly RICE estimates, a decision log, Now / Next / Later roadmap |
| Definition | Markdown specs, revision history, sequential user flows, prototype URLs and 23 templates in each language |
| Delivery | Editable task previews, duplicate checks, sprint filters, drag-and-drop board and release coverage |
| Measurement | Dated readings, goals, trend charts, experiment notes and linked retrospectives |

![PMDesk AI sprint board with four stages](assets/en-task.png)

### Built for one Mac

- Work offline without an account, backend or AI model. Each product has its own records and links. There is no live collaboration or cloud sync.
- Switch between English and Simplified Chinese without changing your records. Write user stories in an English spec or plan a staged rollout in a Chinese PRD. Choose the interface, templates and AI output languages independently. Search in English, Chinese or Pinyin. [See the Chinese workspace](README.zh-CN.md).
- Back up all products and history to JSON. Exchange feedback and time series via [CSV](docs/CSV.md). Share individual documents and release briefs as Markdown. The database and exports are unencrypted. Review them before sharing.
- [Optional AI](docs/AI.md) uses an OpenAI-compatible endpoint, including a local Ollama server. Review and edit the prompt and context before sending. API keys stay in macOS Keychain. Provider policies and charges may apply.

## Installation

> **Upgrading from Planstrand 1.2.0 or Roadsprig 1.1.0?** Save your drafts, export a JSON backup in **Settings & data → Data → Back up…** and quit the previous app with **⌘Q**. Open PMDesk AI 1.2.1 under the same Mac account to continue with your existing library. Run one version at a time. [Upgrade details](docs/GUIDE.md#install-or-upgrade)

**macOS 14 Sonoma or later · Apple silicon and Intel.** Download `PMDesk-AI-1.2.1-universal.dmg` and its `.sha256` file from the [installation page](https://yxl-lab.github.io/PMDesk-AI/#install) or [GitHub Releases](https://github.com/yxl-lab/PMDesk-AI/releases). In Terminal, run this command from the folder containing both files.

~~~sh
shasum -a 256 -c PMDesk-AI-1.2.1-universal.dmg.sha256
~~~

A matching checksum confirms file integrity. Verify the source separately. The app uses an ad hoc signature and **has no Developer ID signature or Apple notarization**. macOS may block the first launch. Review [Apple’s guidance](https://support.apple.com/en-us/102445) or build from source below.

Once you’ve verified the source and checksum, open the disk image, drag **PMDesk AI.app** into **Applications** and launch it there.

**Upgrading on the same Mac?** Leave `~/Library/Application Support/Roadsprig/` in place. PMDesk AI opens your library directly and keeps the bundle ID `io.github.yxl-lab.Roadsprig` and Keychain service `Roadsprig AI`. Importing a backup creates additional copies. [Frequently asked questions](https://yxl-lab.github.io/PMDesk-AI/#faq)

## Build from source

Install Apple Command Line Tools or Xcode. There are no external Swift dependencies. Quit the installed app before running from source. Both builds use the same library.

~~~sh
git clone https://github.com/yxl-lab/PMDesk-AI.git
cd PMDesk-AI
swift run PMDeskAI
~~~

Run `./scripts/test.sh` for the local test suite or `./scripts/build.sh --universal` for a disk image in `dist/`. See [development and architecture](docs/DEVELOPMENT.md) for requirements and visual checks.

## Get involved

What gets lost between a customer conversation and release day? [Share a workflow](https://github.com/yxl-lab/PMDesk-AI/issues/new/choose) using fictional data. English and Chinese reports, localization reviews and pull requests are welcome.

[Website source](website/README.md) · [Design research](docs/DESIGN.md) · [Verification](docs/VERIFICATION.md) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md) · [Security](SECURITY.md) · [MIT license](LICENSE)
