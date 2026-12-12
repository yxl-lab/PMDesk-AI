import Foundation

enum Sample {
    static func product(zh: Bool, now: Date = Date()) -> Product {
        func t(_ en: String, _ cn: String) -> String { zh ? cn : en }
        func date(_ days: Int) -> Date { Calendar.current.date(byAdding: .day, value: days, to: now)! }
        var p = Product(
            name: t("Canopy", "小满协作"),
            vision: t(
                "Help creative teams review their first draft together in under ten minutes.", "让内容团队在十分钟内完成第一次协作审稿。"))
        var items: [Item] = []
        @discardableResult
        func add(
            _ kind: Kind, _ title: String, _ body: String, _ stage: Stage = .todo, _ due: Int? = nil,
            owner: String = "", source: String = "", tags: [String] = [], link: [UUID] = [], pin: Bool = false
        ) -> UUID {
            let next = Item(
                kind: kind, title: title, body: body, stage: stage, owner: owner, source: source, tags: tags,
                due: due.map(date), links: link, pinned: pin, updated: date(-items.count % 8))
            items.append(next)
            for i in items.indices where link.contains(items[i].id) { items[i].links.append(next.id) }
            return next.id
        }
        let alex = t("Alex", "苏言")
        let mia = t("Mia", "林雨")
        let lee = t("Lee", "陈舟")
        let activation = t("Activation", "新手引导")
        let sharing = t("Sharing", "分享")
        let sprint = t("Cycle 12", "第 12 期")
        let f = add(
            .feedback, t("Reviewers get stuck at sign-up", "客户点开审稿链接后卡在注册页"),
            t(
                "“My client was on their phone. They just wanted to approve the draft, so they sent me a screenshot instead.”",
                "“甲方在微信里打开链接，要先注册，最后还是截了张图发到群里让我改。”"), source: t("Support · Juniper Studio", "客服工单 · 木棉工作室"),
            tags: [sharing])
        add(
            .feedback, t("Can we reuse a project checklist?", "每次开新项目都要重建清单"),
            t("“We run the same six checks on every campaign.”", "“每次上新都要走那六个审核步骤，能不能一键复制？”"),
            source: t("Interview · Elm & Co", "访谈 · 拾光电商"), tags: [activation])
        add(
            .feedback, t("Too many emails on busy threads", "评论提醒刷屏，错过了真正的待办"),
            t("“One summary in the evening would be plenty.”", "“每天收工前汇总发一次就好了。”"),
            source: t("Email · Finch", "社群 · 松果设计"), tags: [t("Notifications", "提醒")])
        add(
            .feedback, t("Hard to find the latest version", "找不到最新版本"),
            t("“Which one is ready to share?”", "“发给客户之前，想确认一下哪个才是定稿。”"), .active,
            source: t("Support · Moss", "客服 · 初禾"), tags: [sharing])
        let r = add(
            .research, t("First review · Five agency interviews", "首次审稿 · 五家工作室访谈"),
            t(
                "## Pattern\nFour clients abandoned account creation. Three switched to email.\n\n## Follow-up\nObserve a reviewer on mobile and measure time to first comment.",
                "## 观察\n五位受访者中有四位遇到客户放弃注册，三位改用群聊反馈。\n\n## 下一步\n跟访移动端审稿，记录从打开链接到首次评论的耗时。"), .done, owner: mia, link: [f])
        add(
            .competitor, t("Framefield · Guest access", "云稿 · 外部审阅"),
            t(
                "## Strength\nA reviewer can comment from an expiring link.\n\n## Gap\nThe author cannot revoke access per version.",
                "## 亮点\n分享链接可设置有效期，访客打开即评。\n\n## 差距\n作者无法按版本单独收回权限。"), .done, source: t("Public demo", "公开体验版"),
            tags: [sharing])
        let idea = add(
            .idea, t("Let guests review without an account", "免注册审稿"),
            t("Let a client leave feedback on one draft without joining the workspace.", "客户无需加入工作区，即可对指定稿件发表评论。"),
            .review, owner: alex, tags: [sharing, "Must"], link: [r, f])
        items[items.count - 1].reach = 2400
        items[items.count - 1].effort = 3
        items[items.count - 1].impact = 2
        for (i, name) in [
            t("Reusable kickoff templates", "复用项目模板"), t("Weekly activity digest", "每周动态摘要"),
            t("Highlight the approved version", "标记已确认的稿件"), t("Export comments to PDF", "导出 PDF 批注"),
        ].enumerated() {
            let evidence = items[i < 3 ? i + 1 : 0].id
            add(
                .idea, name, t("Check demand with the next customer cohort.", "在下一轮用户访谈中确认场景和频率。"),
                i == 0 ? .active : .todo, owner: i < 2 ? mia : lee, tags: [i % 2 == 0 ? activation : sharing],
                link: [evidence])
            let j = items.count - 1
            items[j].reach = [1050, 620, 810, 265][i]
            items[j].confidence = [90, 50, 70, 40][i]
            items[j].effort = [2, 1, 2, 1][i]
        }
        let release = add(
            .milestone, t("Guest review beta", "访客审稿内测"),
            t("Roll out to 20 studios and check the first 48 hours.", "首批开放给 20 家工作室，跟踪前 48 小时的使用情况。"), .active, 5,
            owner: alex, tags: ["v2.4"], link: [idea])
        let next = add(
            .milestone, t("Project templates", "项目模板库"), t("Speed up a team's first project.", "帮助新团队快速建好第一个项目。"),
            .todo, 21, owner: mia, tags: ["v2.5"])
        add(
            .milestone, t("Weekly digest", "团队周报"), t("One weekly summary per workspace.", "按工作区推送每周进度。"), .todo, 48,
            tags: ["v2.6"])
        let spec = add(
            .spec, t("Guest review · Product brief", "访客审稿需求说明"),
            t(
                "## Problem\nClients drop out when asked to join a workspace.\n\n## Success criteria\nIncrease first review completion to 65%.\n\n## Acceptance criteria\n- Guests can comment on the shared draft only.\n- Expired links offer a way to request access.\n\n## Non-goals\nAnonymous editing.",
                "## 业务背景\n外部客户不愿为一次审稿注册账号。\n\n## 验收标准\n- 访客只能评论当前稿件\n- 链接过期后可向作者申请访问\n\n## 埋点\n记录链接打开和首次评论，首审完成率目标为 65%。\n\n## 不做\n匿名编辑。"
            ), .review, 1, owner: alex, tags: [sharing], link: [idea, release], pin: true)
        add(
            .design, t("Guest comment flow", "访客评论流程"),
            t(
                "Open a shared draft\nVerify the link\nChoose a display name\nPost a comment\nNotify the author",
                "打开分享稿件\n校验链接\n输入访客昵称\n发布评论\n通知作者"), .done, link: [spec])
        add(
            .decision, t("Expire guest links after 7 days", "访客链接默认七天后失效"),
            t(
                "Reduce accidental access. Authors can revoke a link early. Review after the beta.",
                "减少链接误传的风险。作者可提前收回，内测后复盘。"), .done, owner: lee, link: [spec, r])
        add(
            .task, t("Review the guest permission matrix", "确认访客权限矩阵"),
            t("Check expired and revoked links with engineering.", "和研发走查链接过期、主动撤回两个场景。"), .active, 0, owner: lee,
            tags: [sprint], link: [release, spec], pin: true)
        add(
            .task, t("Finish the beta launch checklist", "补齐内测上线清单"),
            t("Confirm rollback owner and support coverage.", "明确回滚负责人和客服值班安排。"), .review, 1, owner: alex,
            tags: [sprint], link: [release])
        add(
            .task, t("Interview three pilot customers", "约访三家内测工作室"),
            t("Ask about the last handoff, not hypothetical features.", "复盘最近一次交稿过程，关注实际操作。"), .todo, 3, owner: mia,
            tags: [sprint], link: [release, r])
        add(
            .task, t("Verify the mobile event funnel", "核对移动端埋点漏斗"),
            t("Validate the first comment event.", "检查首次评论是否有重复上报。"), .active, -1, owner: alex, tags: [sprint],
            link: [release])
        for title in [
            t("Map the onboarding funnel", "梳理新手漏斗"), t("Select the pilot group", "确定内测名单"),
            t("Check link expiry", "测试链接失效"), t("Draft support replies", "准备客服话术"),
        ] {
            add(.task, title, "", .done, -3, owner: lee, tags: [sprint], link: [release])
        }
        add(
            .task, t("Collect starter checklists", "收集项目清单样例"), "", .todo, 10, owner: mia,
            tags: [t("Cycle 13", "第 13 期")], link: [next])
        let metric = add(
            .metric, t("First review completion", "首审完成率"),
            t("Drafts with a comment in 24 hours ÷ shared drafts.", "分享后 24 小时内收到评论的稿件数 / 分享稿件数。"), .active,
            owner: alex, source: t("Product events", "行为埋点"), link: [release, spec])
        items[items.count - 1].target = 65
        items[items.count - 1].unit = "%"
        items[items.count - 1].readings = [39.5, 42, 41, 46, 43, 45, 51, 50, 54, 52, 56, 58.4].enumerated().map {
            Reading(date: date($0.offset - 11), value: $0.element)
        }
        add(
            .metric, t("Weekly active teams", "周活跃团队"),
            t("Teams sharing at least one draft in seven days.", "七天内至少分享过一次稿件的团队。"), .active)
        items[items.count - 1].target = 500
        items[items.count - 1].readings = [316, 352, 364, 348, 392, 408, 410, 436].enumerated().map {
            Reading(date: date(($0.offset - 7) * 7), value: $0.element)
        }
        add(
            .meeting, t("Beta readiness review", "内测上线评审"),
            t("## Agenda\n- Confirm the pilot cohort\n- Agree on rollback criteria", "## 议程\n- 确认内测范围\n- 明确回滚条件"),
            .todo, 2, owner: alex, link: [release, metric])
        add(
            .note, t("How we measure activation", "新手激活指标口径"),
            t("Count each shared draft once. Exclude internal workspaces.", "以稿件为单位去重，剔除内部团队。"), .done, link: [metric])
        p.items = items
        return p
    }
}
