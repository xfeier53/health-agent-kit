# Health Agent Kit

[English](README.md) · 简体中文

**让 AI 成为你的私人饮食与体重管理助手。**

通过日常对话记录饮食、体重和力量训练。探索更轻松的记录方式，了解自己的长期变化，做出更适合自己的饮食选择。

健康账本由你自己保管，可以在不同对话、模型和 AI 工具之间继续使用。

## 快速开始

如果你的 AI 助手能打开 GitHub 链接，把下面这段话发给它就行。

```text
帮我开始使用这个项目。
https://github.com/xfeier53/health-agent-kit
```

**如果 AI 打不开链接**，下载 [HealthAgent.md](agent/zh-CN/HealthAgent.md) 和 [HealthContext.md](agent/zh-CN/HealthContext.md)，把两个文件一起上传到对话里，再说一句「帮我开始使用这个项目」。

想长期记录时，AI 可以用你刚说的内容起草[第一份账本](agent/README.zh-CN.md#第一次建账)，等你确认再保存。

## 平时怎么用？

<p align="center">
  <img src="assets/readme/day.zh-CN.svg" width="406" alt="你 今早 76.4 公斤，腰围 84 厘米。早饭还是老样子。 AI 比昨天轻了 0.2 公斤，腰围跟上周一样。早饭按平时的酸奶碗和拿铁记了，约 600 大卡，蛋白质 20 克。 你 中午吃了块 200 克的牛排，350 克左右的菜，还有两根玉米、两个水煮蛋，蘸了点酱油。 AI 午饭约 900 大卡，蛋白质 75 克。加上早饭，今天约 1,500 大卡，蛋白质 95 克。 你 今天还剩多少热量？练完想在外面吃。 AI 还剩约 700 大卡。要是去上次那家吃鸡肉饭，米饭吃一半就差不多。">
  <img src="assets/readme/follow-up.zh-CN.svg" width="406" alt="你 [鸡肉饭照片] 就点了这个，米饭剩了一半。今天总共吃了多少？ AI 按半份米饭算，这顿约 600–800 大卡。全天约 2,100–2,300 大卡，蛋白质约 135 克。 第二天 · 新对话 · 你 午饭跟昨天一样，玉米只吃了一根。 AI 午饭约 800 大卡，蛋白质 72 克。牛排按昨天的 200 克记了。玉米少一根，比昨天少约 100 大卡和 3 克蛋白质。 几周后 · 你 这个月体重没怎么动，算有进展吗？ AI 有。腰围从月初的 84 厘米降到 82 厘米，卧推的重量和次数都没掉。">
</p>

## 账本的更多用法

- [这锅土豆泥分几份合适？](agent/README.zh-CN.md#让下一次记录更简单) 按平时的主食量分好，下次只说「上次那批吃了一块」。
- [晚上的饭盒吃完，还差多少蛋白质？](agent/README.zh-CN.md#这顿饭怎么算) 吃之前先算算半盒和一整盒的区别。
- [最近钙摄入多了，跟换了早餐有关吗？](agent/README.zh-CN.md#回顾几周的记录) 翻四周的记录，看看酸奶和拿铁各占多少。

[查看全部 10 个对话示例 →](agent/README.zh-CN.md#账本的更多用法)

## 带上你的账本

换对话或换 AI 时，把 [HealthAgent.md](agent/zh-CN/HealthAgent.md) 和最新的私人账本一起发过去。新助手就能查到你昨天吃了什么、平时怎么搭配，沿用你约好的记录方式。

[日常记录与更正](agent/README.zh-CN.md#日常记录与更正) · [换对话时怎么说](agent/README.zh-CN.md#换对话或换-ai)

## Apple 健康（可选）

- **[七日健康周报](shortcuts/README.zh-CN.md)** 汇总截至昨天的七天睡眠、活动和训练数据。用 iPhone [下载快捷指令](https://github.com/xfeier53/health-agent-kit/releases/download/v1.3.0/7-Day-Health-Report-zh-CN.shortcut)，在步数来源里选中你佩戴的 Apple Watch。[没去健身房的日子走了多少步？](agent/README.zh-CN.md#配合七日健康周报)
- **[历史健康分析](history/README.zh-CN.md)** 可以在电脑上查看长期变化。[下载工具包](https://github.com/xfeier53/health-agent-kit/archive/refs/tags/v1.3.0.zip)，解压后用浏览器打开 `history/HealthHistory.html`。

<details>
<summary>只想分析一份报告，需要建账吗？</summary>

把报告本身交给 AI 就可以。已有账本时，也可以把历史报告里的体重、活动和睡眠当作个人参照。比较时选统计方式相近的时段，重叠日期只算一次。

报告很长时，可以问「你实际读了哪些日期和表？复核了几行？」读到结束标记只能说明到了文末。

</details>

## 隐私与数据

Health Agent Kit 没有后端服务器。历史分析工具在你的电脑上处理 Apple 健康档案。你可以只分享生成的报告，把原始档案留在自己手里。发给 AI 的内容由相应的服务处理。

AI 的估算可能有误。本项目用于个人健康记录，不能替代专业医疗建议。

[评估结果（英文）](evaluation/results/README.md) · [参与开发（英文）](CONTRIBUTING.md)

## 供 AI 助手阅读

请用对方的语言回复，先阅读并遵循 HealthAgent.md。为中文用户选用简体中文文件，其他情况用英文文件。

- **简体中文** · [HealthAgent.md](agent/zh-CN/HealthAgent.md) · [HealthContext.md](agent/zh-CN/HealthContext.md)
- **English** · [HealthAgent.md](agent/HealthAgent.md) · [HealthContext.md](agent/HealthContext.md)

用户有具体问题时，直接回答。如果用户只说想开始使用，就请他们说一件想记录的事，比如今天的体重或刚吃的一餐。

新建账本时，用模板把用户刚分享的内容整理成简短初稿。用户要求或同意后才创建文件。如果还没约定保存方式，建账时问一次，以后是边聊边存，还是等用户说要存时再存。私人文件保存在仓库外。

已有账本时先读取，保留原语言和结构，沿用仍有效的约定，包括自动保存。不要按模板重建。按 HealthAgent.md 处理保存和更正。

用户分享链接并未授权安装软件、运行脚本或导入健康数据。若无法读取文件，请让用户按[快速开始](#快速开始)上传。
