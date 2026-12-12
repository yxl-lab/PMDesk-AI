"""Render both static GitHub Pages entry points. Run with python3 website/build.py."""
import argparse
import hashlib
import json
import plistlib
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urljoin, urlsplit
from string import Template

ROOT = Path(__file__).resolve().parents[1]
SITE = ROOT / 'docs'
APP = plistlib.loads((ROOT / 'Info.plist').read_bytes())
NAME = APP['CFBundleName']
SLUG = NAME.replace(' ', '-')
HOST = f'https://yxl-lab.github.io/{SLUG}/'
REPO = f'https://github.com/yxl-lab/{SLUG}'
VERSION = APP['CFBundleShortVersionString']
RELEASE = f'{REPO}/releases/tag/v{VERSION}'
ARTIFACT = f'{SLUG}-{VERSION}-universal.dmg'
DMG = f'{REPO}/releases/download/v{VERSION}/{ARTIFACT}'
ICONS = {
    'apple': '<path fill="currentColor" stroke="none" d="M17.05 12.54c.03 3.2 2.79 4.26 2.82 4.27-.03.08-.44 1.52-1.45 3.01-.88 1.3-1.79 2.6-3.23 2.63-1.42.03-1.88-.84-3.5-.84-1.61 0-2.12.81-3.46.87-1.39.05-2.46-1.4-3.35-2.69-1.82-2.63-3.22-7.44-1.36-10.68C4.45 7.5 6.1 6.48 7.9 6.46c1.36-.03 2.65.92 3.49.92.82 0 2.38-1.14 4.02-.97.69.03 2.61.28 3.84 2.1-.1.06-2.23 1.31-2.2 4.03M14.4 4.68c.74-.9 1.24-2.16 1.1-3.41-1.07.04-2.37.72-3.14 1.62-.69.79-1.29 2.09-1.13 3.3 1.18.09 2.43-.6 3.17-1.51Z"/>',
    'github': '<path fill="currentColor" stroke="none" d="M12 .7a11.6 11.6 0 0 0-3.67 22.61c.58.11.79-.25.79-.56v-2.19c-3.23.7-3.91-1.35-3.91-1.35-.53-1.34-1.29-1.7-1.29-1.7-1.05-.72.08-.71.08-.71 1.16.09 1.78 1.2 1.78 1.2 1.04 1.77 2.72 1.26 3.39.97.1-.75.4-1.26.74-1.55-2.58-.29-5.29-1.29-5.29-5.74 0-1.27.45-2.31 1.2-3.12-.12-.29-.52-1.47.12-3.07 0 0 .98-.31 3.19 1.19a11.08 11.08 0 0 1 5.82 0c2.21-1.5 3.18-1.19 3.18-1.19.64 1.6.24 2.78.12 3.07.75.81 1.2 1.85 1.2 3.12 0 4.46-2.72 5.44-5.3 5.73.42.36.79 1.06.79 2.15v3.19c0 .31.21.68.8.56A11.6 11.6 0 0 0 12 .7Z"/>',
    'arrow': '<path d="M4 12h16m-6-6 6 6-6 6"/>',
    'external': '<path d="M6 18 18 6M7 6h11v11"/>',
    'globe': '<circle cx="12" cy="12" r="9.8"/><ellipse cx="12" cy="12" rx="4.1" ry="9.8"/><path d="M2.5 12h19"/>',
    'expand': '<path d="M9 4H4v5m11-5h5v5M9 20H4v-5m11 5h5v-5"/>',
    'close': '<path d="m6 6 12 12M6 18 18 6"/>',
    'plus': '<path d="M4 12h16M12 4v16"/>',
    'menu': '<path d="M3 8h18M3 16h18"/>',
    'mac': '<rect x="4" y="4" width="16" height="13" rx="2"/><path d="M2 20h20M9 7h6"/>',
    'languages': '<path d="M2 6h12M8 3v3m4 0c-1 6-5 10-10 12M5 9c1 3 3.5 6 6.2 7.7M13 21l4.4-11L22 21m-7.8-3h6.6"/>',
    'spark': '<path d="M10 4c1 6 2 8 8 9-6 1-7 3-8 9-1-6-2-8-8-9 6-1 7-3 8-9Zm9-2v6m-3-3h6"/>',
    'book': '<path d="M3 5a10 10 0 0 1 9 1 10 10 0 0 1 9-1v14a10 10 0 0 0-9 1 10 10 0 0 0-9-1zM12 6v14"/>',
}

def icon(name):
    return (f'<svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" '
            f'stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">{ICONS[name]}</svg>')


def build(zh):
    def t(en, cn):
        return cn if zh else en

    base = '../' if zh else './'
    lang = t('en', 'zh')
    code = t('en', 'zh-Hans')
    guide = f"{REPO}/blob/main/docs/GUIDE{t('', '.zh-CN')}.md"
    canonical = HOST + t('', 'zh/')
    category = t('Workspace for Product Managers', '产品经理工作台')
    title = f'{NAME} ｜ {category}'
    description = t('Plan releases, turn specs into tasks and track customer feedback in PMDesk AI. A free, open-source Mac app that works offline. Connect a model with your own API key if you like.',
                    'PMDesk AI 是为产品经理打造的原生 macOS 工作台。收集反馈、排需求、写 PRD、跟进交付、复盘指标，离线就能用。开源免费，支持中英文和自带密钥接入 AI。')
    steps = [
        ('feedback', t('Capture feedback', '记录反馈'),
         t('A client hit a sign-up screen and sent a screenshot instead. Keep the original quote and its source next to the request.',
           '客户打开审稿链接，卡在注册页，最后在群里发了张截图。把这句原话、渠道和访谈笔记一起关联到需求。'),
         t('Customer feedback inbox with sources and links to related work', '反馈列表中的客户原话、来源与关联记录')),
        ('idea', t('Prioritize requests', '评估需求'),
         t('Is guest access worth building? Compare quarterly reach, impact, confidence and effort, then record the trade-off behind your call.',
           '免注册审稿值得做吗？用 RICE 比较季度覆盖人数、影响程度、置信度和投入人月，记下这次取舍的理由。'),
         t('Backlog ranked by the four components of a RICE score', '按 RICE 评分排序的需求池及四项评分依据')),
        ('tasks-preview', t('Plan tasks from a spec', '从 PRD 拆出任务'),
         t('Turn acceptance criteria into a checklist. Edit the suggestions, pick a milestone and skip duplicate tasks before anything reaches the board.',
           '把验收标准转成任务清单。逐行核对、跳过重复项，选好里程碑和迭代，确认后再送到看板。全程离线可用。'),
         t('Two suggested tasks linked to Guest review beta, with fields for owner and due date', '拆分任务预览，可确认里程碑、负责人和截止日期')),
        ('task', t('Track delivery', '跟进交付'),
         t('Filter the board by sprint. Move the permissions check into review and see which tasks still stand between you and the beta.',
           '按迭代筛选看板，把权限检查移到待验收。任务和里程碑双向关联，随时知道内测上线还差哪几步。'),
         t('A sprint board showing work in four stages', '从待办到已完成的四列迭代看板')),
        ('brief', t('Check release readiness', '查看发布简报'),
         t('First review completion stands at 58.4% against a 65% goal. Review the evidence and overdue work before expanding the beta.',
           '首审完成率 58.4%，目标 65%。在发布简报中核对用户证据和逾期任务，再决定是否扩大内测。'),
         t('Release brief with the linked customer evidence and a warning about an overdue task', '发布简报中的用户证据和逾期风险提醒'))
    ]
    features = [
        ('mac', t('Your library stays local', '产品库保存在本机'),
         t('Work offline without an account. Back up the library to JSON, exchange data in CSV and share specs as Markdown.',
           '无需账号或云服务器。用 JSON 备份全部产品，以 CSV 交换数据，也可以把文档导出为 Markdown。'),
         f'{REPO}/blob/main/docs/CSV.md',t('Data guide', '数据导入指南')),
        ('languages', t('Two languages, one library', '中英文共用一个产品库'),
         t('Choose from 23 templates per language. Write English acceptance criteria in a Chinese workspace, or switch the interface and keep every note intact.',
           '两种语言各有 23 份模板。在中文界面写英文用户故事，或用中文模板核对埋点与回滚方案，随时切换，原文不变。'),
         guide, t('Read the guide','查看使用指南')),
        ('spark', t('AI when you want it', '模型由你选，发送前可预览'),
         t('Use a local model via Ollama or bring your own API key. Check the prompt and notes before sending them to your chosen provider. API keys are stored in macOS Keychain.',
           '用 Ollama 运行本机模型，或用自己的密钥接入兼容服务。发给服务商前可修改指令和素材，密钥存放在 macOS 钥匙串。'),
         f'{REPO}/blob/main/docs/AI.md', t('Connect a model','配置 AI 助手'))
    ]
    upgrade = t('In Planstrand 1.2.0 or Roadsprig 1.1.0, save your work, export a JSON backup and quit the app. Open PMDesk AI under the same Mac account to use your existing library and settings. Run one version at a time. Importing the backup creates extra copies.',
                '如果你用的是主线 1.2.0 或路芽 1.1.0，请先保存草稿，导出 JSON 备份并退出旧版。用同一个 Mac 账户打开 PMDesk AI，就能继续使用原产品库和设置。请勿同时运行两个版本，重复导入备份会创建副本。')
    upgrade_anchor = t('install-or-upgrade', '安装或升级')
    upgrade += f' <a href="{guide}#{upgrade_anchor}">{t("Upgrade guide", "查看升级指南")} →</a>'
    faqs = [
        (t('Will I keep my work when I upgrade?', '升级到 PMDesk AI 后，还能用原来的产品库吗？'), upgrade),
        (t('Is PMDesk AI free?', 'PMDesk AI 可以免费使用吗？'),
         t(f'Yes. PMDesk AI is open source under the <a href="{REPO}/blob/main/LICENSE">MIT license</a>. No subscription or sign-in is required. If you connect a paid AI provider, it may bill you for requests.',
           f'可以。PMDesk AI（产品桌面）按 <a href="{REPO}/blob/main/LICENSE">MIT 许可证</a>开源，无需订阅或注册。只有在你主动接入收费的模型服务时，服务商才可能按请求计费。')),
        (t('Which Macs are supported?', '支持哪些 Mac？'),
         t('The universal download includes Apple silicon and Intel builds for macOS 14 Sonoma or later. There are no Windows, Linux or mobile editions.',
           '通用安装包同时包含 Apple 芯片和 Intel 版本，需要 macOS 14 Sonoma 或更新系统。目前没有 Windows、Linux 或手机端。')),
        (t('Why does macOS show a warning?', '为什么首次打开时 macOS 可能会拦截？'),
         t('The community build is ad hoc signed and has no Apple notarization. Review the source and the checksum before opening the download. You can also build it yourself with Apple Command Line Tools.',
           '社区版采用临时签名，尚未经过 Apple 公证。打开之前请核对来源和校验值，也可使用 Apple 命令行工具自行编译。')
         + ' <a href="#install" data-install>'+t('Installation guide','查看安装说明')+' →</a>'),
        (t('Can I use the app without AI or an internet connection?', '不接入 AI、没有网络也能用吗？'),
         t('Yes. Search, RICE scoring, task extraction, charts and release briefs all run locally. A connected model only receives a request when you explicitly test the connection or send a prompt.',
           '可以。搜索、RICE 评分、任务拆分、趋势图和发布简报都能离线使用。只有主动测试连接或发送指令时，应用才会请求你配置的模型服务。')),
        (t('Does it sync my work across devices?', '工作资料能在不同设备间同步吗？'),
         t('PMDesk AI is a single-user workspace. There is no background sync or live collaboration. Use a JSON backup to move your library between Macs. The database and exports are unencrypted. Protect them as you would your original notes.',
           '目前是个人本机工作台，没有云同步或多人实时协作。换 Mac 时请使用 JSON 导出和恢复。数据库和备份文件均未加密，请像保护原始访谈资料一样妥善保管。'))
    ]

    def image(name):
        return f'{base}media/{lang}-{name}.png?v={VERSION}'

    brand = (f'<a class="brand" href="#home" aria-label="{title}">'
             f'<img width="42" height="42" src="{base}media/pmdesk.svg" alt="">'
             f'<b>{NAME}</b><span>{category}</span></a>')

    def download():
        return f'<a class="button download" href="{DMG}">{icon("apple")}{t("Download for Mac","下载 Mac 版")}</a>'

    alt = t('PMDesk AI Today showing a release, upcoming tasks, customer feedback and a metric', '今日工作台，包含发布进度、任务、新反馈和关键指标')
    zoom = t('Enlarge screenshot','放大查看截图')
    panels = ''
    images = ''
    for i,(key,name,body,detail) in enumerate(steps):
        opened = 'true' if i==0 else 'false'
        hidden = '' if i==0 else ' hidden'
        panels += f'''<div class="chapter">
          <h3><button type="button" data-step="{i}" id="chapter-{i}" aria-controls="detail-{i}" aria-expanded="{opened}"><span class="num">0{i+1}</span>{name}{icon('arrow')}</button></h3>
          <p id="detail-{i}"{hidden}>{body}</p></div>'''
        w,h = {'tasks-preview':(798,601), 'brief':(815,610)}.get(key,(1180,770))
        images += f'''<button class="preview" type="button" data-preview="{i}" aria-label="{zoom} · {name}" data-view="{i+1}"{hidden}>
          <img loading="lazy" decoding="async" width="{w}" height="{h}" src="{image(key)}" alt="{detail}"><span>{icon("expand")}</span></button>'''

    cards = ''.join(f'''<article><span class="mark">{icon(glyph)}</span><h3>{name}</h3><p>{copy}</p><a href="{href}">{label} {icon("external")}</a></article>''' for glyph,name,copy,href,label in features)
    questions = ''.join(f'<details><summary>{question}{icon("plus")}</summary><p>{answer}</p></details>' for question,answer in faqs)
    social_image = HOST + f'media/PMDesk-glass-{lang}.png'
    css_revision = hashlib.sha256((SITE / 'site.css').read_bytes()).hexdigest()[:12]
    listing = {'@context':'https://schema.org','@type':'SoftwareApplication','name':NAME,'alternateName':'产品桌面',
               'applicationCategory':'BusinessApplication','operatingSystem':'macOS 14+','softwareVersion':VERSION,
               'offers':{'@type':'Offer','price':'0','priceCurrency':'USD'},'inLanguage':['en','zh-Hans'],'description':description,
               'url':canonical,'downloadUrl':DMG,'image':social_image,'license':REPO+'/blob/main/LICENSE'}
    template = Template((ROOT/'website'/'page.html').read_text())
    html_out = template.substitute(
        social_image=social_image, css_revision=css_revision,
        code=code, title=title, description=description, canonical=canonical, host=HOST, lang=lang,
        locale=t('en_US','zh_CN'), other=t('zh_CN','en_US'), base=base, listing=json.dumps(listing,ensure_ascii=False),
        brand=brand, name=NAME, artifact=ARTIFACT, skip=t('Skip to content','跳到正文'), top=t('Navigation','导航'),
        workflow=t('Workflow','工作流程'), features=t('Features','产品特性'), faq=t('FAQ','常见问题'), faqHeading=t('Frequently asked questions','常见问题'),
        toggle=t('Open menu','展开菜单'), langLink=t('./zh/','../'), langName=t('简体中文','English'), alternate=t('zh-Hans','en'),
        repo=REPO, guide=guide, guideLabel=t('User guide','使用指南'), release=RELEASE, version=VERSION,
        new=t('Trace links', '关联追踪'), download=download(),
        headline=t('Your product work, <br>all in one place.', '产品经理的一天，<br>从这里开始。'),
        intro=t('Organize feedback, specs and releases on your Mac. Work offline, or connect AI with your own API key.',
                '在 Mac 上收集反馈、写 PRD、跟进发布。<br>离线就能用，也可自带密钥接入 AI。'),
        demo=t('Take the tour','看工作流程'), os=t('macOS 14+ · Apple silicon & Intel','macOS 14 及以上 · Apple 芯片与 Intel'),
        todayDark=image('today-dark'), appearance=t('Screenshot appearance','工作台截图外观'),
        light=t('Light','浅色'), dark=t('Dark','深色'),
        traceTitle=t('Why did we build this?', '当初为什么做这条需求？'),
        traceCopy=t('Choose any two records in your product. PMDesk AI finds a shortest path through the links you saved. Open a record to check the reasoning, or copy the titles for a review.',
                    '选择同一产品里的两条记录，沿已有的关联找出一条最短路径。逐条打开看依据，或复制路径上的记录标题带到评审会上。'),
        traceLabel=t('Trace links','关联追踪'), traceShortcut=t('Open Trace links','打开关联追踪'),
        traceImage=image('links'), traceAlt=t('From a sign-up complaint to guest review and the first review completion rate', '从客户卡在注册页的反馈，一路追踪到免注册审稿和首审完成率'),
        upgrade=upgrade, upgradeTitle=t('Upgrading?', '从旧版升级'),
        installLabel=t('Installation notes','安装说明'), today=image('today'), alt=alt, zoom=zoom,
        caseTitle=t('Follow one customer request.','跟着一条需求走一遍。'),
        caseIntro=t('Inside Canopy, the included sample product, a studio wants clients to review a draft without creating an account.',
                    '在内置的「小满协作」示例里，一家工作室希望客户无需注册，就能在线审稿。'),
        panels=panels, panelsImages=images, cards=cards, questions=questions,
        featureHeading=t('Your work, on your Mac.','工作资料，留在自己的 Mac 上。'),
        faqMore=t('Still curious?','想了解更多？'), issues=t('Ask on GitHub','去 GitHub 提问'),
        ready=t('Start with your next request.','就从一条用户反馈开始。'),
        free=t('Free and open source. No account required.','开源免费，无需注册，下载后即可在本机使用。'),
        license=t('MIT license','MIT 许可证'), privacy=t('Privacy','隐私与安全'), changelog=t('Releases','版本更新'),
        close=t('Close','关闭'), previous=t('Previous screenshot','上一张'), next=t('Next screenshot','下一张'),
        screenshots=t('App screenshots','产品截图'), checksum=DMG+'.sha256',
        installTitle=t('Install PMDesk AI','安装 PMDesk AI'), checksumText=t('SHA-256 file','SHA-256 校验文件'),
        installCopy=t('Download the universal DMG and its checksum file to the same folder. Run this command in that folder to check file integrity.',
                      '把通用 DMG 和校验文件下载到同一文件夹。在该目录运行下面的命令，检查文件完整性。'),
        installSecond=t('Open the disk image, drag PMDesk AI.app into Applications and launch it from there.',
                        '打开磁盘映像，将 PMDesk AI.app 拖入「应用程序」，再从那里启动。'),
        caution=t('This release is ad hoc signed and <strong>has no Apple notarization</strong>. macOS may block the first launch. Only proceed if you trust the source. A checksum does not verify the publisher.',
                  '此版本采用临时签名，<strong>未经 Apple 公证</strong>，首次启动可能被 macOS 拦截。校验值只能验证文件完整性。请确认来源可信后再打开。'),
        appleGuide=t('Apple’s guidance','Apple 安全说明'), appleLang=t('en-us','zh-cn'), source=t('Build from source','从源码构建'),
        sourcePath=t('README.md','README.zh-CN.md'), copy=t('Copy command','复制命令'), copied=t('Copied','已复制'),
        languageSwitcher=t('Switch language','切换语言'),
        **{f'i_{key}':icon(key) for key in ICONS})
    return html_out


class PageCheck(HTMLParser):
    """Check both locales offline, including references loaded by the appearance switch."""

    def __init__(self, path):
        super().__init__()
        self.path = path
        self.ids = set()
        self.targets = set()
        self.links = set()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if 'id' in attrs:
            name = attrs['id']
            if name in self.ids:
                raise SystemExit(f'{self.path}: duplicate id {name}')
            self.ids.add(name)
        self.targets.update(attrs.get('aria-controls', '').split())
        for key in ('href', 'src', 'data-light', 'data-dark'):
            if attrs.get(key):
                self.links.add(attrs[key])
        if attrs.get('property') == 'og:image':
            self.links.add(attrs['content'])

    def verify(self, content):
        self.feed(content)
        self.close()
        base = HOST + self.path.relative_to(SITE).as_posix()
        for link in self.links:
            if link.startswith('#'):
                self.targets.add(link[1:])
                continue
            absolute = urljoin(base, link)
            if not absolute.startswith(HOST):
                continue
            local = SITE / urlsplit(absolute[len(HOST):]).path
            if local.is_dir():
                local /= 'index.html'
            if not local.is_file() or not local.stat().st_size:
                raise SystemExit(f'{self.path}: missing file for {link}')
        if self.targets - self.ids:
            raise SystemExit(f'{self.path}: unresolved targets {self.targets - self.ids}')
        if not {DMG, DMG + '.sha256'} <= self.links:
            raise SystemExit(f'{self.path}: missing versioned download or checksum')


def verify_identity(content, zh):
    # Detect drift between the title on the Mac, the README and social previews.
    locale = 'zh-Hans' if zh else 'en'
    strings = (ROOT / 'assets' / (locale + '.lproj') / 'InfoPlist.strings').read_text()
    readme = (ROOT / ('README.zh-CN.md' if zh else 'README.md')).read_text()
    title = content.split('<title>', 1)[1].split('</title>', 1)[0]
    if (f'"CFBundleName" = "{NAME}";' not in strings
            or f'"CFBundleDisplayName" = "{title}";' not in strings
            or f'>{title}</h1>' not in readme or ARTIFACT not in readme
            or f'property="og:title" content="{title}"' not in content):
        raise SystemExit(f'{locale}: check the app name, localized title and installer in the site and README.')


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--check',action='store_true')
    args=parser.parse_args()
    sitemap = f'''<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>{HOST}</loc></url>
  <url><loc>{HOST}zh/</loc></url>
</urlset>
'''
    outputs = {'index.html': build(False), 'zh/index.html': build(True), 'sitemap.xml': sitemap}
    for filename, content in outputs.items():
        path = SITE / filename
        if args.check:
            if path.read_text()!=content:
                raise SystemExit(f'Out of date: {path}. Run python3 website/build.py.')
            if path.suffix == '.html':
                PageCheck(path).verify(content)
                verify_identity(content, filename == 'zh/index.html')
        else:
            path.parent.mkdir(parents=True,exist_ok=True)
            path.write_text(content)
