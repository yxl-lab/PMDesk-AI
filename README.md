<p align="center"><a href="https://yxl-lab.github.io/Roadsprig/"><img src="assets/logo.png" alt="Roadsprig" width="100"></a></p>

<h1 align="center">Roadsprig</h1>
<p align="center"><b>Trace every release back to a customer need.</b></p>
<p align="center">Native macOS · Local SQLite · English & 简体中文 · Optional BYOK AI · MIT</p>
<p align="center"><a href="README.zh-CN.md">简体中文</a> · <a href="https://yxl-lab.github.io/Roadsprig/">Website</a> · <a href="https://github.com/yxl-lab/Roadsprig/releases/latest">Download</a> · <a href="docs/GUIDE.md">Walkthrough</a> · <a href="docs/AI.md">Connect a model</a> · <a href="CONTRIBUTING.md">Contribute</a></p>

Roadsprig is a product manager’s workspace for Mac. Keep interviews, backlog scores, specs, delivery tasks and outcomes in one local library. When someone asks **“Why are we shipping this?”**, open the release brief and follow the links back to the original requests.

![Roadsprig Today with the next release, first review completion, upcoming work and new feedback](assets/en-today.png)

### Try it with a real decision

[Take the five-step tour](https://yxl-lab.github.io/Roadsprig/#workflow) to follow a customer request from feedback to release review. No installation required.

Open **Canopy**, the fictional sample product. Your team is considering a guest review beta. A client abandoned sign-up and sent a screenshot instead.

1. Press **⌘K** and search for **Juniper**. Follow the request to its interview notes and backlog item. Adjust the confidence estimate to see how the RICE ranking changes.
2. Open **Product specs → Guest review · Product brief → Plan tasks**. Review the suggested acceptance criteria, pick a sprint and create linked tasks. Check the board and the milestone’s updated progress.
3. In **Roadmap**, select **Brief**. Compare first review completion with the goal, find overdue work, and draft a retrospective. Export the brief to Markdown. Customer quotes are optional.

[Follow the full walkthrough](docs/GUIDE.md) or start with a blank product and press **⇧⌘F** to capture your first request.

| Plan tasks from a spec | Follow a release back to evidence |
| --- | --- |
| ![Review extracted tasks and select a milestone](assets/en-tasks-preview.png) | ![The release brief groups evidence, decisions, delivery and outcomes](assets/en-brief.png) |

### What stays connected

| Work | Tools |
| --- | --- |
| Discovery | Feedback inbox, research notes, side-by-side competitors, sources, tags and backlinks |
| Prioritization | Sortable quarterly RICE estimates, a decision log, Now / Next / Later roadmap |
| Definition | Markdown specs, revision history, sequential user flows, prototype URLs and 23 templates in each language |
| Delivery | Reviewed task extraction, duplicate checks, sprint filters, drag-and-drop board and release coverage |
| Measurement | Dated readings, goals, trend charts, experiment notes and linked retrospectives |

![The sprint board in Roadsprig](assets/en-task.png)

### Built for one Mac

- No account, daemon, hosted backend or model required. Workspaces stay in **~/Library/Application Support/Roadsprig/**. There is no live collaboration or cloud sync.
- English and Simplified Chinese share the same records. Pick an English product brief or a Chinese rollout review in either interface. Search in English, Chinese or Pinyin. [See the Chinese workspace](README.zh-CN.md).
- Back up all products and history to JSON. Exchange feedback and time series via [CSV](docs/CSV.md). Share individual documents and release briefs as Markdown. The database and exports are plain text. Review them before sharing.
- [Optional AI](docs/AI.md) uses an OpenAI-compatible endpoint, including a local Ollama server. Review and edit the prompt and context before sending. API keys stay in macOS Keychain. Provider policies and charges may apply.

## Installation

**macOS 14 Sonoma or later.** The [installation guide](https://yxl-lab.github.io/Roadsprig/#install) includes the universal DMG, its SHA-256 file and a copyable verification command. Both files are also available on [GitHub Releases](https://github.com/yxl-lab/Roadsprig/releases). For version 1.1.0, run this command in the folder containing both files.

~~~sh
shasum -a 256 -c Roadsprig-1.1.0-universal.dmg.sha256
~~~

Open the disk image and drag Roadsprig into Applications. This build is ad hoc signed and has **no Apple notarization**. macOS may block the first launch. Only proceed if you trust the source and have verified the file. See [Apple’s guidance](https://support.apple.com/en-us/102445) or build from source below. A matching checksum checks file integrity, not the identity of the publisher.

## Build from source

Install Apple Command Line Tools or Xcode. There are no external Swift dependencies.

~~~sh
git clone https://github.com/yxl-lab/Roadsprig.git
cd Roadsprig
swift run Roadsprig
~~~

Run **./scripts/test.sh** for the local test suite or **./scripts/build.sh --universal** for a disk image in dist. See [development and architecture](docs/DEVELOPMENT.md) for requirements and visual checks.

## Get involved

What gets lost between a customer conversation and release day? [Share a workflow](https://github.com/yxl-lab/Roadsprig/issues/new/choose) using fictional data. English and Chinese reports, localization reviews and pull requests are welcome.

[Website source](website/README.md) · [Design research](docs/DESIGN.md) · [Verification](docs/VERIFICATION.md) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md) · [Security](SECURITY.md) · [MIT license](LICENSE)
