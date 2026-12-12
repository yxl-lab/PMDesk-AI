# PMDesk AI security and privacy · 安全与隐私

## Report a vulnerability

Use **Report a vulnerability** in the repository’s [Security tab](https://github.com/yxl-lab/PMDesk-AI/security) if available. Otherwise, open a public issue requesting a private contact channel. Keep technical details, customer data and credentials out of that issue. In private, include the affected version, impact and a minimal example using invented data.

## Know where your data goes

- PMDesk AI stores the library in `~/Library/Application Support/Roadsprig/`. Anyone with access to your Mac user account may be able to read it. The app does not encrypt its SQLite database or JSON, CSV and Markdown exports. Protect backups as carefully as the original data. Deleted text can remain in earlier snapshots, revisions or exports.
- The app has no telemetry or background sync. Opening an external link hands it to another app. Before sharing a document or brief, check titles, quotes, source names, owners, decisions and URLs. Excluding feedback quotes can still leave sensitive details in other fields.
- [AI requests](docs/AI.md) go to the endpoint you choose when you test the connection or send a prompt. Check the destination and redact sensitive context. API keys are stored in macOS Keychain and excluded from JSON backups.
- When upgrading from Planstrand or Roadsprig, back up your work and quit the old app first. All three versions use the same library, bundle ID `io.github.yxl-lab.Roadsprig` and Keychain service `Roadsprig AI`. Run only one version at a time. If macOS asks for Keychain access, verify the requesting app.

## 私下报告安全漏洞

如果仓库的 [Security 页面](https://github.com/yxl-lab/PMDesk-AI/security)提供 **Report a vulnerability**，请优先使用。否则，请在公开议题里只索取私密联系方式，避免披露漏洞细节、客户资料或凭据。通过私密渠道说明受影响版本、影响范围和最小复现步骤，并使用虚构数据。

## 数据存放与对外发送

- PMDesk AI 将产品库保存在 `~/Library/Application Support/Roadsprig/`。能登录此 Mac 用户账户的人可能读到其中的文件。应用未对 SQLite 数据库及 JSON、CSV、Markdown 导出文件单独加密。请妥善保管备份。删除记录后，旧快照、文档历史和导出文件中仍可能留有原文。
- 应用不收集遥测，也不在后台同步。外部链接由其他应用打开。分享文档或发布简报前，请检查标题、用户原话、来源、负责人、决策和网址。即使关闭「附上反馈原文」，其他字段也可能包含敏感信息。
- 只有主动测试连接或发送请求时，[AI 助手](docs/AI.md)才会访问指定接口。请核对目标地址，删除素材里的敏感信息。API 密钥保存在 macOS 钥匙串中，JSON 备份不含密钥。
- 从主线或路芽升级时，请先备份，再退出旧版。新旧版本共用产品库、Bundle ID `io.github.yxl-lab.Roadsprig` 和钥匙串服务 `Roadsprig AI`。请勿同时运行。如果系统询问是否允许访问钥匙串，请检查发起请求的应用。
