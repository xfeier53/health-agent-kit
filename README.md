# Health Agent Kit

用自己的 AI 助手维护健康账本。可以直接开始记饮食与训练，也可以先回顾 Apple 健康历史。三个部分按需使用，无需搭建网站或服务器。

| 你想做什么 | 打开哪个文件 |
| --- | --- |
| 用 AI 建立个人账本 | [HealthAgent.md](agent/HealthAgent.md) 和 [HealthContext.md](agent/HealthContext.md) |
| 查看历史或下载报告 | [HealthHistory.html](history/HealthHistory.html) |
| 在 Mac 上快速把 ZIP 转成 TXT | [HealthReport.command](history/HealthReport.command) |
| 每周从 iPhone 生成周报 | 由维护者发来的已签名版「七日健康周报.shortcut」 |

## 先建账

把 `agent/` 中的两个 Markdown 文件发给自己的 Agent。如果已经有个人账本，用它替换空白模板。可以直接发送下面这句话。

> 请按照 HealthAgent.md 开始。先看我提供的资料，再逐步了解我的目标。给我看建账方案后再保存。以后只有我明确说“更新账本”时才改文件。

把生成的个人账本放在项目目录之外。换对话时带上最新账本。Agent 的文件权限因平台而异，请核对每次保存结果。

## 历史报告 · 二选一

在 iPhone 的「健康」里点头像，选择「导出所有健康数据」，把生成的 ZIP 传到电脑。请先下载并解压本项目，健康档案 ZIP 保持原样。

**网页**　双击 `history/HealthHistory.html`，在 Safari 或 Chrome 中选择健康 ZIP。检查来源和比较日期，点击「下载完整报告 TXT」。若浏览器无法直接解压，解压健康档案后选择 `export.xml` 或 `导出.xml`。网页可单独使用，无需安装 Node.js。

**Mac 脚本**　需要 Node.js 22 或更高版本。双击 `history/HealthReport.command`，选取 ZIP 或 XML。报告保存在原文件旁，Finder 会选中它。同名文件会自动编号。也可以在项目目录运行下列命令，把路径换成自己的文件。

```bash
bash history/HealthReport.command "$HOME/Downloads/export.zip"
```

两种入口生成相同默认口径的 TXT。脚本按手表统计步数，HRV 与静息心率取所有来源，以首次称重日期为比较起点，窗口为 28 天。没有称重时使用导出日前 28 天。可用网页调整。报告排除导出当天，睡眠按入夜日归属，缺测不补零。报告自带分析请求，按需作为附件交给 Agent。

## iPhone 每周使用

1. 打开收到的已签名文件，点 **Add Shortcut**。点卡片右上角 **…**。
2. 找到第一个 **Find Health Samples**，确认 **Type is Steps**。点 **Source is** 旁的蓝色占位项，从系统列表选择自己的 Apple Watch。无需手输名称。如果点不了，删除该条 Source 条件，使用 **Add Filter → Source is** 重选。保留日期条件和按天分组。
3. 首次运行按需授权读取步数、锻炼分钟、活动能量、静息心率、心率变异性及睡眠。有时间范围选项时，过去 30 天及未来数据足够生成周报。
4. 如果复制时遇到大量数据分享限制，先检查系统提示。愿意授权时，在设置 → App → 快捷指令 → 高级中开启 **Allow Sharing Large Amounts of Data**。这项设置影响整个快捷指令 App。剪贴板授权可以先选 **Allow Once**。
5. 周一醒来并同步手表后运行。它会把截至昨天的七日汇总复制到本机剪贴板。先粘贴检查，再决定是否发给 Agent。更换手表后重选来源。

第一次请用一个完整日期核对手表步数。手机和手表合并后的数字可能更高。锻炼忘记结束时请向 Agent 说明。历史报告和周报的重叠日期只计一次。

## 维护者 · 签一次即可分享

[仓库中的快捷指令](shortcuts/七日健康周报.shortcut) 未签名。在 Mac 上进入项目根目录运行下面两条命令。签名前先确认文件是未绑定个人设备的通用版，Apple 会收到用于验证的副本。

```bash
mkdir -p signed
shortcuts sign --mode anyone --input "shortcuts/七日健康周报.shortcut" --output "signed/七日健康周报.shortcut"
```

把 **signed/** 里的成品发给朋友，或作为私有仓库 Release 附件分发给有权访问的人。只有改动快捷指令后才需要重新签名。重新签名前移走旧成品。只想用周报的朋友拿到这一个签名文件就够了。

## 隐私与限制

网页和转换脚本在本地处理数据，不会自动上传。TXT 包含精确日期、睡眠、称重和训练等敏感信息，请先检查再分享。关闭页面不会删除下载的文件或剪贴板内容。不要提交真实健康档案、个人账本或已绑定设备的快捷指令。设备数据和估算适合观察趋势，不能用于诊断。
