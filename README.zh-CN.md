<p align="center"><a href="https://yxl-lab.github.io/PMDesk-AI/zh/"><img src="assets/logo.png" alt="PMDesk AI" width="100"></a></p>

<h1 align="center">PMDesk AI ｜ 产品经理工作台</h1>
<p align="center"><b>产品经理的一天，从这里开始。</b></p>
<p align="center">原生 macOS 应用 · 本地存储 · 中英文双语 · 可选 AI 助手 · MIT 开源</p>
<p align="center"><a href="README.md">English</a> · <a href="https://yxl-lab.github.io/PMDesk-AI/zh/">产品官网</a> · <a href="https://github.com/yxl-lab/PMDesk-AI/releases/latest">下载安装包</a> · <a href="docs/GUIDE.zh-CN.md">上手指南</a> · <a href="docs/AI.md">配置模型</a> · <a href="CONTRIBUTING.md">参与贡献</a></p>

**PMDesk AI**（产品桌面）是为产品经理设计的 Mac 工作台。早上打开「今日」，就能看到下一次发布的进度、要跟进的任务和新反馈。评审会上有人问「这条需求最早是谁提的？上线后解决了吗？」打开发布简报，就能从里程碑查到当时的工单、访谈、取舍理由和最新指标。日常工作可以离线完成，也可以接入自己的模型，辅助撰写 PRD 和复盘。

![今日工作台中的发布进度、关键指标、逾期跟进和用户反馈](assets/zh-today.png)

### 免注册审稿，值得做吗？

[在官网查看五步演示](https://yxl-lab.github.io/PMDesk-AI/zh/#workflow)，看看团队如何从客户反馈走到发布评审，无需安装应用。

首次启动时选择虚构示例「小满协作」。客户在微信里打开审稿链接，一看要注册就退了出去，最后把截图发回群里提意见。你要带着这个问题开一次需求评审。

1. 按 **⌘K** 搜索「木棉」，从客服工单进入访谈和关联需求。在需求池里调整置信度，看看 RICE 得分怎么变。
2. 打开「需求文档 → 访客审稿需求说明 → 拆分任务」。核对验收清单，选里程碑和迭代标签，确认后就能在看板里分派跟进。重复任务会自动跳过。
3. 在「路线图」打开「发布简报」。检查逾期任务，看看首审完成率（58.4%）离目标（65%）还差多少，再起草复盘。可以导出 Markdown，默认不附上反馈原文。

**这条工单和首审完成率有什么关系？** 按 **⇧⌘L** 打开「关联追踪」，选择「客户点开审稿链接后卡在注册页」和「首审完成率」。工作台会沿着当前产品已有的关联，找出一条最短路径。点开沿途的记录就能查阅当时的依据，全程在本机运行，无需 AI。

![关联追踪将注册页反馈、访客审稿需求、里程碑和首审完成率连起来](assets/zh-links.png)

[跟着案例走一遍完整流程](docs/GUIDE.zh-CN.md)，或创建空白产品，按 **⇧⌘F** 记录第一条反馈。

| 把验收标准拆成迭代任务 | 从一次发布追溯用户证据 |
| --- | --- |
| ![确认任务拆分和里程碑](assets/zh-tasks-preview.png) | ![查看发布简报和用户证据](assets/zh-brief.png) |

### 日常工作

PMDesk AI 支持 12 类记录。你可以在官网[按工作场景查看功能](https://yxl-lab.github.io/PMDesk-AI/zh/#features)。

| 工作场景 | 可用工具 |
| --- | --- |
| 收集问题 | 用户反馈、访谈笔记、用户旅程模板、竞品并排对比、来源与标签 |
| 评估和排期 | RICE 评分排序、决策记录、当前与中远期路线图 |
| 写清方案 | Markdown 编辑、版本恢复、顺序流程图、原型链接、中英文各 23 份模板 |
| 研发跟进 | 批量拆任务、迭代筛选、拖拽看板、里程碑进度、发布风险提示 |
| 验证效果 | 目标值与趋势图、实验记录、复盘草稿、关联资料和知识笔记 |

![PMDesk AI 迭代看板](assets/zh-task.png)

### 中英文共用一个产品空间

可以跟随系统，也可以切换到 English 或简体中文。界面语言、模板语言、AI 输出语言可以分别设置。英文需求文档从用户故事和验收条件展开，中文模板会提醒你走查异常流程、埋点口径和回滚方案。切换语言不会改写原文。搜索支持中文、拼音、拼音首字母和英文。[查看英文工作台](README.md)

### 数据和模型

- 无需注册或部署服务器。每个产品有独立的记录和关联。当前版本供个人在本机使用，未提供多人实时协作或云同步。
- 在「设置与数据」中导出 JSON 完整备份。导入备份会添加独立副本。也可以通过 [CSV](docs/CSV.md) 批量导入反馈和指标读数。数据库及导出文件未经单独加密，请妥善保管。
- 核心功能可离线使用。[可选的 AI 助手](docs/AI.md)支持本机 Ollama 或兼容 OpenAI Chat Completions 的接口。API 密钥保存在 macOS 钥匙串。请求前可以编辑指令与素材。使用外部服务时，请核对发送内容和计费规则。

## 安装

> **从主线（Planstrand 1.2.0）或路芽（Roadsprig 1.1.0）升级**　保存草稿，在旧版「设置与数据 → 数据 → 导出备份…」中导出 JSON，再按 **⌘Q** 退出旧版。用原来的 Mac 用户账户打开 PMDesk AI 1.2.1，即可继续使用原产品库。请勿同时运行多个版本。[查看升级说明](docs/GUIDE.zh-CN.md#安装或升级)

需要 **macOS 14 或以上版本**，通用安装包包含 Apple 芯片和 Intel 两种架构。从[官网安装页](https://yxl-lab.github.io/PMDesk-AI/zh/#install)或 [GitHub Releases](https://github.com/yxl-lab/PMDesk-AI/releases) 下载 `PMDesk-AI-1.2.1-universal.dmg` 和对应的 `.sha256` 校验文件。将两个文件放在同一目录，在终端中进入该目录后执行以下命令。

~~~sh
shasum -a 256 -c PMDesk-AI-1.2.1-universal.dmg.sha256
~~~

校验值可以检查文件完整性，发布者身份需另行核实。应用使用临时签名，**没有 Developer ID 签名，未经 Apple 公证**。macOS 可能拦截首次启动。可参考 [Apple 的说明](https://support.apple.com/zh-cn/102445)，也可以从源码构建。

确认来源可信且校验通过后，打开 DMG，将 **PMDesk AI.app** 拖到「应用程序」，再从那里启动。

**在同一台 Mac 上升级时**，PMDesk AI 沿用原目录 `~/Library/Application Support/Roadsprig/`、Bundle ID `io.github.yxl-lab.Roadsprig` 和钥匙串服务 `Roadsprig AI`。请保留原目录，重复导入备份会增加产品副本。[查看常见问题](https://yxl-lab.github.io/PMDesk-AI/zh/#faq)

## 从源码运行

安装 Apple 命令行工具或 Xcode 后即可运行。无第三方 Swift 依赖。源码运行时会使用同一产品库，请先退出已安装的应用。

~~~sh
git clone https://github.com/yxl-lab/PMDesk-AI.git
cd PMDesk-AI
swift run PMDeskAI
~~~

运行 `./scripts/test.sh` 执行本地回归，运行 `./scripts/build.sh --universal` 在 `dist/` 目录生成安装包。详见[架构与开发说明](docs/DEVELOPMENT.md)。

## 参与项目

欢迎用中文或英文[分享产品工作中的卡点](https://github.com/yxl-lab/PMDesk-AI/issues/new/choose)。请用虚构案例替代真实客户资料。也欢迎改进模板、校对本地化表达或提交代码。

[官网源码](website/README.md) · [设计调研](docs/DESIGN.md) · [回归记录](docs/VERIFICATION.md) · [后续方向](ROADMAP.md) · [更新日志](CHANGELOG.md) · [隐私与安全](SECURITY.md) · [MIT 许可证](LICENSE)
