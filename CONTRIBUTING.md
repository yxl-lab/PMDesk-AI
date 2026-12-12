# Contributing to PMDesk AI · 贡献指南

We welcome issues and pull requests in English and Simplified Chinese. A helpful first contribution is a [workflow example](https://github.com/yxl-lab/PMDesk-AI/issues/new/choose). What decision were you trying to make? Where did you lose track of the evidence? Use a fictional product such as Canopy and remove customer details, private URLs and keys from logs and screenshots.

1. Fork the repository and create a topic branch. See the [development guide](docs/DEVELOPMENT.md) for build and test commands. Discuss major changes to storage, protocols or dependencies in an issue first.
2. Keep each change focused on one workflow. For new record types, check storage compatibility, links in both directions, search, templates and CSV. Document migration and rollback if the data format changes. Preserve [library and Keychain compatibility](docs/DEVELOPMENT.md#upgrade-compatibility) for existing users.
3. Write for each language in its own context. Check long titles, narrow windows, dark appearance and keyboard access. Switching languages must leave saved records intact.
4. Run the relevant tests and report what you checked and what remains untested. For visible changes, include before and after screenshots using fictional data. Keep generated disk images, personal databases, local settings and model responses out of Git.

Contributions use the [MIT license](LICENSE). For vulnerabilities, follow the [private reporting instructions](SECURITY.md).

## 中文贡献指南

欢迎用中文或英文[提出问题或分享工作场景](https://github.com/yxl-lab/PMDesk-AI/issues/new/choose)。可以用「小满协作」举例，说明当时需要做什么决定、在哪一步找不到依据。截图和日志请先去掉客户资料、私有链接及密钥。

1. Fork 仓库后新建分支，参照[开发说明](docs/DEVELOPMENT.md)构建和测试。涉及存储结构、协议或依赖的大改动，请先开议题讨论。
2. 每次提交聚焦一个场景。新增记录类型时，请检查存储兼容性、双向关联、搜索、模板及 CSV 导入导出。数据格式变更需要说明迁移与回退方案。请保留[旧版的产品库路径、配置和钥匙串标识](docs/DEVELOPMENT.md#upgrade-compatibility)。
3. 中英文文案分别按使用习惯撰写，检查长标题、窄窗口、深色模式和键盘操作。切换界面语言应保留用户原文。
4. 提交时写明已验证的范围和未覆盖的情况。界面改动请附上使用虚构数据的前后对比图。请勿提交安装包、个人数据库、本机设置或模型回复。

贡献采用仓库的 [MIT 许可证](LICENSE)。发现安全漏洞请按[安全说明](SECURITY.md)私下报告。
