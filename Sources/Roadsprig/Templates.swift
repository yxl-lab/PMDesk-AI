/// Templates are deliberately independent of the interface locale. The first
/// entry is the default when a user starts a related document.
enum Templates {
    static func body(for kind: Kind, zh: Bool) -> String {
        entries(for: kind, zh: zh)[0].body
    }

    static func entries(for kind: Kind, zh: Bool) -> [(name: String, body: String)] {
        switch kind {
        case .feedback:
            return zh
                ? [
                    (
                        "用户原声",
                        """
                        ## 用户原话
                        > 保留原文，隐去姓名和联系方式。

                        ## 触发场景
                        用户当时想做什么？在哪一步遇到问题？

                        ## 回访
                        - [ ] 核实影响范围和临时解决办法
                        - [ ] 关联需求后，约定下一次反馈时间
                        """
                    )
                ]
                : [
                    (
                        "Voice of the customer",
                        """
                        ## In their words
                        > Paste a redacted quote here.

                        ## Context
                        What were they trying to do? What got in the way?

                        ## Close the loop
                        - [ ] Check the impact and any workaround
                        - [ ] Link the request and agree on a follow-up date
                        """
                    )
                ]
        case .research:
            return zh
                ? [
                    (
                        "用户访谈",
                        """
                        ## 访谈目标
                        这次访谈要验证哪一个假设？

                        ## 用户画像
                        角色、使用频率和典型场景。用编号替代个人信息。

                        ## 最近一次真实经历
                        - 当时的触发因素
                        - 具体步骤、卡点与替代方案
                        - 用户原话与观察记录

                        ## 结论和待验证问题
                        哪些现象支持假设？有哪些反例？接下来还要访谈谁？
                        """
                    ),
                    ("用户旅程", "## 目标与起点\n\n## 逐步记录\n- 行为与触点\n- 预期和情绪\n- 受阻原因\n- 可改进的机会\n\n## 优先验证的环节"),
                ]
                : [
                    (
                        "Jobs-to-be-done interview",
                        """
                        ## Research question
                        What choice are we trying to understand?

                        ## Participant
                        Role, context and current alternatives. Use a pseudonym.

                        ## Walk me through the last time
                        - What triggered the search for a better way?
                        - What almost stopped you from switching?
                        - How did you know the job was done?

                        ## Evidence and interpretation
                        Capture quotes separately from insights. What would disprove our working theory?
                        """
                    ),
                    (
                        "Journey map",
                        "## Starting point and desired outcome\n\n## For each step\n- Touchpoint and action\n- Expectations and emotions\n- Friction and workarounds\n- Opportunities\n\n## Where to investigate next"
                    ),
                ]
        case .competitor:
            return zh
                ? [
                    (
                        "竞品拆解",
                        """
                        ## 对比范围
                        记录版本、观察日期、目标客群和收费方式。

                        ## 同一场景走查
                        - 核心入口与完成路径
                        - 关键限制、异常处理和付费节点
                        - 与自家产品的差异及证据

                        ## 可验证的机会
                        哪些做法值得尝试？哪些不适合我们的用户？为什么？
                        """
                    )
                ]
                : [
                    (
                        "Competitive teardown",
                        """
                        ## Where we compete
                        Compare audience, positioning and price. Note the version and date.

                        ## Run the same job in both products
                        - First useful outcome and time to get there
                        - Trade-offs, failure paths and paywalls
                        - Evidence for each claim

                        ## Implications
                        Where should we differentiate? What could we test cheaply?
                        """
                    )
                ]
        case .idea:
            return zh
                ? [
                    (
                        "需求评估",
                        """
                        ## 场景和痛点
                        谁在什么情况下遇到困难？关联用户反馈或访谈记录。

                        ## 预期收益
                        说明季度覆盖人数、影响程度、置信度和人月估算的依据。

                        ## 方案与取舍
                        最小可交付范围是什么？本期放弃了哪些方案？

                        ## 验收口径
                        - [ ] 关键行为可完成
                        - [ ] 指标和观察周期明确
                        """
                    ),
                    (
                        "Kano 分析",
                        "## 用户群与功能\n\n## 如果提供该功能，用户感受如何？\n\n## 如果不提供，用户感受如何？\n\n## 样本分布与判定\n基本型、期望型、魅力型、无差异或反向。把结论写入标签。"
                    ),
                ]
                : [
                    (
                        "Opportunity brief",
                        """
                        ## Customer problem
                        Who runs into this, when and how often? Link evidence.

                        ## Why now?
                        Explain the estimates for quarterly reach, impact, confidence and effort.

                        ## Smallest useful change
                        What could we ship first? What would we leave out?

                        ## How we'll know
                        - [ ] The customer can finish the job
                        - [ ] We have a measure and a review date
                        """
                    ),
                    (
                        "Kano assessment",
                        "## Segment and capability\n\n## How would they feel if we offered it?\n\n## How would they feel without it?\n\n## Response mix and classification\nTag the result as basic, performance, delight, indifferent or reverse."
                    ),
                ]
        case .milestone:
            return zh
                ? [
                    (
                        "版本发布计划",
                        """
                        ## 版本目标
                        明确目标用户、预期收益和上线日期。

                        ## 发布范围
                        关联本次需求、任务与验收文档。列出跨团队依赖。

                        ## 上线检查
                        - [ ] 冒烟测试与关键埋点验收
                        - [ ] 灰度人群、放量节奏与告警配置
                        - [ ] 回滚阈值、操作人和应急预案
                        - [ ] 更新公告与客服口径
                        """
                    ),
                    ("版本公告", "## 本次更新\n\n## 使用方法\n\n## 影响范围与注意事项\n\n## 已知问题与反馈渠道"),
                ]
                : [
                    (
                        "Launch checklist",
                        """
                        ## Launch goal
                        Who gets this first? What should change for them?

                        ## Release scope
                        Link the spec, tasks and dependencies. Identify the go/no-go owner.

                        ## Before rollout
                        - [ ] Verify the critical path and tracking
                        - [ ] Agree on rollout cohorts and guardrail alerts
                        - [ ] Rehearse the rollback and confirm who's on call
                        - [ ] Prepare release notes and support guidance
                        """
                    ),
                    (
                        "Release notes",
                        "## What's new\n\n## How to get started\n\n## Who's affected\n\n## Known issues and feedback"
                    ),
                ]
        case .task:
            return zh
                ? [
                    ("研发任务", "## 交付内容\n\n## 前置依赖\n\n## 自测与验收\n- [ ] 主流程通过\n- [ ] 边界与异常场景通过\n- [ ] 验收结果已同步"),
                    ("缺陷记录", "## 环境与版本\n\n## 复现路径\n1. \n\n## 实际表现与预期结果\n\n## 影响范围与绕行方案"),
                ]
                : [
                    (
                        "User story",
                        "As a [role], I want to [action] so I can [outcome].\n\n## Acceptance criteria\n- [ ] Given … when … then …\n- [ ] Recovery path covered\n\n## Dependencies"
                    ),
                    (
                        "Bug report",
                        "## Environment and build\n\n## Steps to reproduce\n1. \n\n## Expected vs. actual behavior\n\n## Impact and workaround"
                    ),
                ]
        case .metric:
            return zh
                ? [
                    ("指标口径", "## 业务目标\n\n## 计算口径\n定义分子、分母、去重规则和排除条件。\n\n## 数据来源与统计周期\n\n## 波动原因及下一步"),
                    ("A/B 实验", "## 假设与最小可接受提升\n\n## 实验人群、分流方式和时长\n\n## 核心指标与护栏指标\n\n## 结果、局限和放量决策"),
                    ("季度 OKR", "## 目标\n\n## 关键结果\n- KR1 起点、目标值、负责人\n- KR2 起点、目标值、负责人\n\n## 本周进展、风险和下一步"),
                ]
                : [
                    (
                        "Metric definition",
                        "## Outcome\n\n## Calculation\nSpecify the numerator, denominator, exclusions and deduplication rules.\n\n## Data source and cadence\n\n## What changed and why"
                    ),
                    (
                        "Experiment readout",
                        "## Hypothesis and minimum worthwhile effect\n\n## Cohorts, assignment and duration\n\n## Primary metric and guardrails\n\n## Results, limitations and rollout decision"
                    ),
                    (
                        "Quarterly OKRs",
                        "## Objective\n\n## Key results\n- KR1 baseline, target and owner\n- KR2 baseline, target and owner\n\n## Progress, risks and next steps"
                    ),
                ]
        case .spec:
            return zh
                ? [
                    (
                        "产品需求文档",
                        """
                        ## 背景与目标
                        当前业务问题、用户场景、衡量指标和目标值。

                        ## 需求范围
                        - 必须交付
                        - 本期不做
                        - 依赖和风险

                        ## 功能说明
                        从入口到完成逐步描述角色、前置条件和业务规则。关联流程图和原型。

                        ## 异常与边界
                        空状态、权限不足、重复提交、超时与恢复。

                        ## 埋点与验收
                        - [ ] 确认事件名、触发时机、属性和去重口径
                        - [ ] 逐条验证主流程和异常场景
                        - [ ] 明确灰度范围、监控阈值与回滚方案

                        ## 待确认事项
                        每项写明负责人和最晚答复时间。
                        """
                    ),
                    ("需求评审", "## 评审目标与参与人\n\n## 核心方案与备选项\n\n## 争议点和结论\n\n## 依赖、排期与验收安排"),
                    ("MoSCoW 范围", "## 必须有\n\n## 应该有\n\n## 可以有\n\n## 本期不做"),
                ]
                : [
                    (
                        "Product requirements",
                        """
                        ## Problem and evidence
                        Who is struggling today? Link customer requests and research.

                        ## What success looks like
                        State a baseline, a target and a time frame.

                        ## User stories
                        As a [role], I want to [action] so I can [outcome].

                        ## Scope and non-goals
                        Describe the smallest useful release. Link the flow or prototype.

                        ## Acceptance criteria
                        - [ ] Given … when … then …
                        - [ ] Empty, error and recovery states work
                        - [ ] Analytics events and rollout guardrails are in place

                        ## Open questions
                        Who will resolve each question, and by when?
                        """
                    ),
                    (
                        "Request for comments",
                        "## Decision needed and review deadline\n\n## Context and constraints\n\n## Proposal and alternatives\n\n## Trade-offs and unresolved questions"
                    ),
                    ("MoSCoW scope", "## Must have\n\n## Should have\n\n## Could have\n\n## Won't have this time"),
                ]
        case .design:
            return zh
                ? [
                    ("新用户引导", "## 首次使用\n- 进入欢迎页\n- 选择使用场景\n- 创建第一个项目\n- 查看示例成果"),
                    ("异常恢复", "## 网络异常\n- 提交表单\n- 请求超时\n- 保留输入并提示重试\n- 重新提交\n- 查看确认页"),
                ]
                : [
                    (
                        "First-run experience",
                        "## First session\n- Open welcome screen\n- Pick a use case\n- Create a workspace\n- Explore a sample project"
                    ),
                    (
                        "Error recovery",
                        "## Connection lost\n- Submit the form\n- Request times out\n- Keep inputs and offer retry\n- Try again\n- See confirmation"
                    ),
                ]
        case .decision:
            return zh
                ? [
                    ("方案决策", "## 决策结论与日期\n\n## 业务约束和判断依据\n\n## 备选方案、成本与风险\n\n## 后续影响\n什么情况需要重新评估？")
                ]
                : [
                    (
                        "Decision record",
                        "## Decision and date\n\n## Context and evidence\n\n## Options and trade-offs\n\n## Consequences\nWhat would make us revisit this call?"
                    )
                ]
        case .meeting:
            return zh
                ? [
                    ("会议纪要", "## 会议目标和参会人\n\n## 已确认结论\n\n## 遗留问题\n\n## 行动项\n- [ ] 事项、负责人、截止日期"),
                    ("迭代复盘", "## 目标与实际结果\n\n## 偏差及根因\n\n## 值得保留的做法\n\n## 下轮改进\n- [ ] 改进项、负责人、验证时间"),
                    ("产品周报", "## 本周进展与核心数据\n\n## 风险及需要协调的资源\n\n## 下周重点"),
                ]
                : [
                    (
                        "Meeting notes",
                        "## Goal and attendees\n\n## Decisions\n\n## Open questions\n\n## Action items\n- [ ] Task, owner and due date"
                    ),
                    (
                        "Sprint retrospective",
                        "## Outcome vs. plan\n\n## What helped us move faster?\n\n## What got in our way?\n\n## One change for next sprint\n- [ ] Experiment, owner and check-in date"
                    ),
                    ("Weekly update", "## Wins and key numbers\n\n## Risks and asks\n\n## Priorities for next week"),
                ]
        case .note:
            return zh
                ? [
                    ("知识卡片", "## 核心观点\n\n## 案例和出处\n\n## 适用条件与反例\n\n## 可尝试的行动")
                ]
                : [
                    (
                        "Field note",
                        "## Key takeaway\n\n## Examples and sources\n\n## When this applies and when it doesn't\n\n## Something to try"
                    )
                ]
        }
    }
}
