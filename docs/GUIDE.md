# Your first release in PMDesk AI

[简体中文](GUIDE.zh-CN.md) · [CSV reference](CSV.md) · [AI setup](AI.md)

Use the sample to answer a product review question. **Should we expand guest access beyond the first 20 studios?** By the end, you’ll have a release brief, a way to check the numbers and a follow-up for the next cycle.

## Install or upgrade

PMDesk AI runs on macOS 14 or later. You can use the workspace offline without an account, a server or an AI key.

**Upgrading from Planstrand 1.2.0 or Roadsprig 1.1.0?** Save your drafts in the old app. Choose **Settings & data → Data → Back up…** and keep the JSON file somewhere private. Quit the old app with **⌘Q** before opening PMDesk AI 1.2.1. Run one version at a time.

Download the [universal disk image](https://yxl-lab.github.io/PMDesk-AI/#install) and verify the checksum. Open it, drag **PMDesk AI.app** into **Applications** and launch the copy there.

If you’re upgrading under the same Mac account, check that your products and links are present. PMDesk AI opens your library in place. Leave `~/Library/Application Support/Roadsprig/` where it is. Importing a backup would create additional copies.

The bundle ID (`io.github.yxl-lab.Roadsprig`) and Keychain service (`Roadsprig AI`) are unchanged. If macOS asks for Keychain access again, check that the request comes from the app you installed.

The downloadable build is ad hoc signed and has no Apple notarization. macOS may block the first launch. See the [installation notes](../README.md#installation). To build locally with Xcode Command Line Tools, run [`./scripts/build.sh`](../scripts/build.sh) from the repository root and open `dist/PMDesk AI.app`.

## Open a workspace

- Choose **English** and **Explore the Canopy sample**. The sample is editable and stays on this Mac. Its dates are relative to the day you add it.
- Already working on a product? Open **Settings & data → Data → Add a sample product → Canopy · English**. The product menu at the top of the sidebar switches workspaces. Use **New product…** for your own work and **Edit product…** to set its vision and goals.
- **Today** shows the next release, upcoming work, a metric when available and new feedback. Pin an item in the editor to keep it on Today. Drag the sidebar edge to adjust its width.

## Follow a request through the beta

### 1. Find the customer behind the request

Press **⌘K**, search for `Juniper` and open **Reviewers get stuck at sign-up**. A client on a phone sent a screenshot instead of joining a workspace. The **Feedback** item keeps the customer’s words and the source together. In **Related work**, open **First review · Five agency interviews**. This **Research** note gives you a second piece of evidence and a question for your next interview.

In **Competitors**, open **Framefield · Guest access**. Link it to **Let guests review without an account** with **Link existing → Done**, then press **⌘S**. Open the backlog item to see the link from the other side. As you add alternatives, use **Compare** to read their notes side by side.

For a new request, capture the quote with **⇧⌘F** and tag it with a customer segment. Link an existing item if the need is already known. Otherwise, **Save and create linked… → Backlog item** saves the feedback and opens a separate draft. Give that draft its own title and save it.

### 2. Test the priority and scope

In **Backlog**, click a numeric column to sort. The guest review item scores **1,280**. It could reach 2,400 people per quarter, with impact 2, confidence 80% and three person-months of work. The calculation is `2,400 × 2 × 0.8 ÷ 3`. Enter `80` in **Confidence (%)**. Select **How RICE works** for a refresher.

Open **Guest review · Product brief** in **Product specs**. Its acceptance criteria limit a guest to the shared draft. Follow its links to two records that explain the design.

- **User flows** shows **Guest comment flow** as a sequence. In **Write**, enter one step per line. **Flow** skips headings and quoted lines beginning with `#` or `>`. Use **Prototype URL** to link an interactive design.
- **Decisions** records why **Expire guest links after 7 days** was chosen. Add a condition for revisiting it, such as pilot customers losing access during a long review.

### 3. Get ready to ship

In **Roadmap**, find the **Guest review beta** card and expand **Linked work**. A fresh sample has four of eight tasks complete. Only tasks directly linked to this milestone count toward progress.

In **Board**, choose **Cycle 12**. Review **Verify the mobile event funnel** with its owner. Once verified, drag the card to **Done** or use its **…** menu. The change saves immediately. Return to the milestone to check that progress is now five of eight. To add a task to this release, use **… → Add linked task** on the milestone. A sprint tag filters the board. It does not link a task to a milestone.

**Try batch planning after checking those counts.** Open the spec and click **Plan tasks**. This saves the spec first. PMDesk AI suggests tasks from unchecked to-dos and bullets under acceptance headings. Review the text line by line. Remove anything that is already covered. Pick the milestone, sprint tag, owner and due date. Creation skips matching board titles and duplicates within the list. Cancel the preview to leave the board alone. A single task created from a spec also inherits a unique unreleased milestone. If more than one is eligible, pick one in Related work.

### 4. Check the result

In **Metrics**, **First review completion** is 58.4% against a 65% target, a gap of 6.6 percentage points. Hover over the line to inspect earlier readings. Open the linked **Notes** item **How we measure activation** to check deduplication and exclusions before comparing cohorts.

Use the **+** on a metric card to log a dated reading, or [import observations from CSV](CSV.md). To correct a reading, open the metric, remove it under **Measurements → History**, enter the replacement and save. The **Experiment readout** template helps document the hypothesis, guardrails and limitations. PMDesk AI charts the readings you provide. It does not assign users to experiments or establish causality.

**Trace the metric back to a customer.** Close the editor and choose **Trace links** in the toolbar or press **⇧⌘L**. A fresh Canopy sample opens with **Reviewers get stuck at sign-up** under **From** and **First review completion** under **To**. If you see a different pair, click either field to search by title, notes or source.

Use **Swap records** to start from the metric. Follow three links across four records. You’ll see the beta milestone or the brief, then the backlog item and finally the customer request. Click any record to inspect it. **Copy titles** puts the record types and titles on the clipboard. Check them before sharing.

Trace links finds a shortest path through the links saved in your current product. It runs entirely on your Mac, without AI. If two records have no path, check **Related work** for a missing link. A path tells you how the team connected the work. Use the pilot data to assess the effect on customers.

### 5. Make the rollout decision

Select **Brief** on the roadmap card or open **Next release** on Today. The **Release brief** groups customer evidence, scope and decisions, specs and flows, delivery, outcomes and follow-up. Check the warnings for missing evidence, tasks or readings, overdue work and releases with unfinished tasks.

The brief starts with the milestone’s direct links and follows selected upstream links through specs, backlog items, research and decisions. Link tasks, metrics and meeting notes directly to the milestone to include them. Use **Edit milestone** to fix a missing link.

- **Export Markdown…** saves a snapshot. **Include feedback quotes** is off by default. Even with it off, titles, sources, owners, the milestone description and decision text can contain sensitive information. Read the file before sharing it.
- **Draft retrospective** creates a linked **Meetings** draft using the same quote setting. Record what you learned, who owns the next step and when to check again. A reasonable next step for Canopy is to compare the pilot cohort with the baseline before expanding access. Press **⌘S**. Reopen the brief and look under **Follow-up**.

## Write in the language your team uses

In **Settings & data → General**, choose **System**, **English** or **简体中文** and a light, dark or system appearance. Interface changes preserve saved content. To explore a separately written Chinese example, add **小满协作 · 简体中文** from **Data**.

Open **Templates** in the editor and choose either language. The selected template is appended to your draft. Try **Product requirements** for user stories and acceptance criteria, or **产品需求文档** for event tracking, rollout checks and rollback planning. Review the result in **Preview**. **Export** saves the current title and text as Markdown. **Save** commits the draft to the library and closes the editor.

Optional **Ask AI** starts with an editable copy of the draft and includes readings for a metric. The sidebar assistant starts with blank notes. Choose an output language independently, review the destination and redact sensitive material before **Send & generate**. Remote providers receive the request and may charge for it. Check the result before inserting and saving. See [model setup and data handling](AI.md).

## Recover work and move Macs

| What you need | What to use |
| --- | --- |
| An earlier title or body | **History → Restore this version**, then save. Other fields and links stay as they are. |
| The previous library state | **Settings & data → Data → Undo last change…** returns the entire library to its state before the last write. Imports and switching products count as writes. |
| A portable copy | **Back up…** exports all products, relationships and text history as plain-text JSON. Keep it private. **Import backup…** adds separate copies. A fresh installation can import from the welcome screen. |
| A spreadsheet | **Export CSV…** covers the current product. Reimporting rows can create duplicates. Use JSON for migration. |

The local database is in `~/Library/Application Support/Roadsprig/Library.sqlite`. **Show data folder** opens its directory. PMDesk AI has no built-in team sync. Owner names are labels and don’t notify anyone. Model settings and Keychain credentials stay outside the backup. Configure them separately on another Mac.

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| ⌘K | Search the current product or run a command. Use ↑ ↓ and Return to select. |
| ⇧⌘L | Trace links between two records in the current product |
| ⌘N / ⇧⌘F | Create an item on the current page (a task on Today) / capture feedback |
| ⌘1 / ⌘2 / ⌘3 / ⌘4 | Today / Feedback / Backlog / Roadmap |
| ⌘5 / ⌘6 / ⌘7 | Board / Metrics / Product specs |
| ⌘B / ⌘I | Bold / italic in the Markdown editor |
| ⌘S / Esc | Save and close / cancel editing |
| ⌃⌘S / ⌘, | Toggle the sidebar / open Settings |
