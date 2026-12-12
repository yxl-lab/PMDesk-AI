# PMDesk AI CSV guide · 批量导入与导出

## Capture a round of customer calls

Save a UTF-8 CSV file with a header row. Select the destination product in PMDesk AI and choose **Settings & data → Data → Import CSV…**. Omit `kind` for feedback. A quote, comma or line break inside a cell requires double quotes around the cell. Double any literal quote. Standard CRLF and LF files both work, with or without the UTF-8 byte order mark.

```csv
title,body,source,tags,owner,due
Invite link expired,"I opened the invite, but it said ""Expired"".",Support,Onboarding;Teams,Alex,2026-12-21
Mobile export,"Can I share a PDF from my phone?",Interview,Export;Mobile,Sam,
```

## Track outcomes over time

```csv
metric,date,value,unit,target
Weekly activation,2026-12-01,42.5,%,55
Weekly activation,2026-12-08,47.2,%,55
```

The importer matches a metric by exact title within the selected product, creates it if missing, and appends readings in date order. An explicit target updates the existing target. Omit the target to preserve it. New metrics default to 100. Match existing units. Ambiguous names, inconsistent targets in one file, invalid dates and missing values abort the whole import. A date and value must appear together. You can also import a metric with no readings by leaving both blank.

Use one row per observation. Importing the same file again appends the rows again. An import reports logical row numbers starting at 1 for the header, excluding blank rows. Unknown columns are ignored. Use a period for the decimal point and keep units in their own column.

## Columns · 字段说明

| English | 中文 | Values / 填写方式 |
| --- | --- | --- |
| title | 标题 | Required unless metric is given / 与指标名称二选一 |
| body, source | 正文，来源 | Text, original quote or source / 记录原话或出处 |
| tags | 标签 | Separate with semicolons / 用分号分隔 |
| kind | 类型 | feedback, research, competitor, idea, milestone, task, metric, spec, design, decision, meeting, note |
| stage | 状态 | todo, active, review, done 或对应类型的界面状态 |
| owner, due | 负责人，截止日期 | Text and YYYY-MM-DD / 姓名和日期 |
| reach, impact, confidence, effort | 覆盖人数，影响力，置信度，投入 | Backlog RICE. Confidence 0–100 and effort above zero / 需求评分，置信度用百分数，投入大于零 |
| metric | 指标名称 | Implies metric kind / 按指标名称匹配 |
| date, value | 日期，数值 | YYYY-MM-DD and a finite number / 日期和数值需成对填写 |
| unit, target | 单位，目标值 | Optional / 可选 |

**Export** includes one product, with one row per reading. CSV is a flat interchange format. Use JSON backups for links, revision history, full timestamps and IDs. To reduce [spreadsheet formula risk](https://owasp.org/www-community/attacks/CSV_Injection), PMDesk AI quotes fields and prefixes formula-like text with an apostrophe, which remains on reimport. When working with untrusted CSVs, import text as text in your spreadsheet. Applications vary in how they handle escapes after saving.

## 从反馈整理到效果复盘

准备带表头的 UTF-8 CSV 文件。在 PMDesk AI 中切换到目标产品，再点「设置与数据 → 数据 → 导入 CSV…」。中英文表头均可。未填写类型的普通记录会进入「用户反馈」。正文含英文逗号、双引号或换行时，请用英文双引号包住整个单元格，正文中的每个双引号写两次。

```csv
标题,正文,来源,标签,负责人,截止日期
邀请链接失效,"同事转发给我的链接，到晚上就打不开了。",工单,邀请；新手引导,小林,2026-12-21
```

需求也可以带着 RICE 评分一起导入。

```csv
类型,标题,状态,覆盖人数,影响力,置信度,投入
需求,邀请到期后重新申请,可排期,800,2,60,4
```

上线后，每行填写一次观测数据。数值用小数点，单位单独填写。

```csv
指标名称,日期,数值,单位,目标值
首周激活率,2026-12-01,42.5,%,55
首周激活率,2026-12-08,47.2,%,55
```

导入会在当前产品内按名称精确匹配指标，找不到就创建。每次导入都会追加记录，重复导入也会重复追加。读数按日期排序。填写目标值会更新现有目标，留空则保留原值，新指标默认目标为 100。日期和数值可以同时留空，先建指标再记录数据。请保持单位一致，同一次导入中同一指标使用同一目标值。

同名指标不唯一、单位冲突、日期无效或读数缺项都会中止整次导入。错误提示中的第 1 行是表头，空行不计，正文内的换行不另计。额外的未知列会被忽略。

导出仅包含当前产品，指标按读数分行。若要保留关联、版本历史、精确时间和记录 ID，请使用 JSON 备份。为降低表格软件误执行公式的风险，导出时会给疑似公式的文本加上英文单引号，重新导入时会保留它。处理来源不明的文件时，请在表格软件中将文本列按纯文本导入。
