# PMDesk AI ｜ Workspace for Product Managers / 产品经理工作台

[English website](https://yxl-lab.github.io/PMDesk-AI/) · [中文官网](https://yxl-lab.github.io/PMDesk-AI/zh/) · [App source](../Sources/PMDeskAI/)

The English and Simplified Chinese pages share one template. GitHub Pages publishes the static files in `docs/` on the `main` branch. The site runs without a backend or API credentials.

中英文官网共用一套模板，由 GitHub Pages 从 `main` 分支的 `docs/` 目录发布。网站独立于桌面应用运行，无需配置服务器或模型密钥。

| Change · 修改内容 | File · 文件 |
| --- | --- |
| Layout · 页面布局 | [page.html](page.html) |
| Copy and localization · 双语文案 | [build.py](build.py) |
| Styling and interactions · 样式与交互 | [site.css](../docs/site.css) · [site.js](../docs/site.js) |
| Published pages · 生成的页面 | [English](../docs/index.html) · [简体中文](../docs/zh/index.html) · [Sitemap](../docs/sitemap.xml) |

## Preview locally · 本地预览

Run these commands from the repository root with Python 3. 在仓库根目录用 Python 3 执行以下命令。

~~~sh
python3 website/build.py
python3 website/build.py --check
python3 -m http.server 9186 --bind 127.0.0.1 -d docs
~~~

Open [English](http://127.0.0.1:9186/) and [简体中文](http://127.0.0.1:9186/zh/) to check the tour, Trace links, the appearance switch and installation links. Press Ctrl+C to stop the preview.

请分别打开两个语言版本，检查工作流程、关联追踪、深浅色预览和安装链接。按 Ctrl+C 停止预览。

## Publish · 发布

Commit both generated pages and the sitemap with the source changes. The download links use the app version in [Info.plist](../Info.plist). When the version changes, check that the universal DMG and its checksum are available in [Releases](https://github.com/yxl-lab/PMDesk-AI/releases).

请将生成的两个页面和站点地图与源码改动一起提交。下载链接使用应用版本号，发布新版本时请核对通用安装包和校验文件是否均可下载。更新截图请使用虚构的示例产品。
