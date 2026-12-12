# Contributing · 参与贡献

English and Chinese are both welcome. A useful first contribution is a short, repeatable example of a product decision that was hard to document. Use fictional data. Remove keys, private URLs and customer details before posting screenshots or logs.

1. Fork the repository and create a topic branch. See [Development](docs/DEVELOPMENT.md) for build and test commands.
2. Keep a change focused on one workflow. For new record types, cover storage compatibility, bidirectional links, templates, search and CSV. Document any migration and provide a rollback path.
3. When copy changes, write for each locale. Check long titles, small windows, dark appearance and keyboard access. Avoid translating customer text or changing user data on a locale switch.
4. Run the tests and explain what you verified. Include a before/after view for visible changes. Keep generated disk images, personal databases, local settings and model responses out of Git.

Contributions are under the repository's MIT license. Raise a design issue before large protocol, storage or dependency changes. For security reports use [the private reporting guidance](SECURITY.md).

欢迎使用中文提交问题和代码。请从一个具体工作场景出发，使用虚构数据说明遇到的困难。涉及文案时，请同时检查中英文语境、紧凑窗口、深色模式和键盘操作。修改存储结构需说明迁移与回退方式。提交前运行[开发指南](docs/DEVELOPMENT.md)中的测试，注明覆盖范围。请勿提交真实客户资料、密钥、数据库、模型输出或安装包。贡献采用仓库内的 MIT 许可证。
