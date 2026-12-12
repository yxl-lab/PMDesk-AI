# Security and privacy

Use GitHub's private **Report a vulnerability** option in the repository's Security tab when available. If unavailable, open an issue requesting a private contact channel without including sensitive information, exploit details or real data. Include the affected version, a minimal synthetic example and impact in your private report.

Roadsprig stores data under the current user's Application Support folder. Anyone with access to that Mac account may read its files. SQLite, JSON, CSV and Markdown contents are plain text. Protect backups as carefully as the original data. Deleting a record is not secure erasure. Previous library snapshots, revisions and exports may contain it.

The app makes no telemetry or background sync requests. Model requests go to the chosen endpoint when the user explicitly tests or sends. Model credentials live in macOS Keychain. Opening external links leaves the app. Review quotes, source names, decisions, links and customer data before exporting or sending anything.

## 安全与隐私

如仓库 Security 页面提供私密漏洞报告入口，请优先使用。否则请先通过空白问题索取私密联系方式，勿公开漏洞细节、真实数据或凭据。请在私密报告中说明受影响版本、最小复现和影响。

数据库、导出文件和备份未单独加密。删除记录后，历史版本、上一份快照和已导出的文件仍可能包含相关内容。应用不收集遥测，也不在后台同步。测试或发送 AI 请求前请核对目标地址和内容，导出前请检查原话、来源、链接和决策详情。
