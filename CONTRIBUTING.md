# 开发与维护

[← 返回项目首页](README.md)

面向想修改代码、维护快捷指令或发布新版本的人。普通使用请看[首页](README.md)。

## 项目结构

```text
health-agent-kit/
├── README.md               首页，面向普通用户
├── CONTRIBUTING.md         本文件
├── agent/                  AI 健康账本
│   ├── README.md
│   ├── HealthAgent.md      给 AI 的使用说明
│   └── HealthContext.md    空白账本模板
├── shortcuts/              iPhone 七日健康周报
│   ├── README.md
│   └── 七日健康周报.shortcut  未签名源文件
├── evaluation/             AI 健康账本的评估：场景、评分标准和结果
└── history/                历史健康分析
    ├── README.md
    ├── HealthHistory.html  单文件网页
    └── HealthReport.command  Mac 命令行脚本（Node.js）
```

三个部分互相独立：账本只依赖 Markdown 和用户自选的 AI；周报只依赖 iPhone 的快捷指令和健康 App；历史分析只读取用户导出的健康档案。改其中一部分时，一般不需要动另外两部分。

## 设计原则

目前的取舍如下，确有需要时可以讨论调整：

- **本地优先**：工具读取健康档案的过程只在用户自己的设备上进行，没有后端服务，也不需要注册。用户把报告或账本发给 AI 是用户自己的选择，不属于工具的处理过程。
- **运行时不联网**：网页设置了禁止网络请求的内容安全策略，脚本不调用网络。
- **单文件网页**：HealthHistory.html 不依赖外部脚本、字体或 CDN，下载后可以离线打开。
- **轻量脚本**：HealthReport.command 只用 Node.js 22 自带的模块，不需要 npm 安装依赖。
- **原生快捷指令**：周报只用 Apple 快捷指令自带的动作。
- **Markdown 管理说明和账本**：方便用户在任何 AI 和编辑器里使用。
- 不引入构建工具、测试框架和遥测。

## 历史统计代码

HealthHistory.html 和 HealthReport.command 各自包含一份共享统计代码，位于以下两行注释之间：

```text
// ==== 共享核心开始：……
// ==== 共享核心结束 ====
```

两份必须逐字一致，网页和脚本才会生成相同的报告。修改统计逻辑时，两边同时改。网页里另有一行「// ==== 读取部分结束 ====」，后台读取线程会截取到这一行为止，修改时请保留。

在仓库根目录检查一致性。标记缺失、顺序错误、内容为空或两边不同时，命令会报错并以非零状态退出：

```bash
node -e '
const fs=require("fs"),B="// ==== 共享核心开始",R="// ==== 读取部分结束",E="// ==== 共享核心结束";
const core=f=>{const s=fs.readFileSync(f,"utf8"),a=s.indexOf(B),r=s.indexOf(R),b=s.indexOf(E);
if(a<0||r<0||b<0||!(a<r&&r<b)||s.indexOf(B,a+1)>=0||s.indexOf(E,b+1)>=0){console.error(f+"：共享核心标记缺失、重复或顺序错误");process.exit(1)}
const c=s.slice(a,b);if(c.split("\n").length<10){console.error(f+"：共享核心内容为空");process.exit(1)}return c};
if(core("history/HealthHistory.html")!==core("history/HealthReport.command")){console.error("网页和脚本的共享核心不一致");process.exit(1)}
console.log("共享核心一致")' && bash -n history/HealthReport.command
```

**回归验证**：用临时脚本在仓库外生成合成的 export.xml（几天到几年的虚构记录），再做以下检查。临时脚本、合成数据和生成的报告不要提交；真实健康数据只用于本机核对，不写进测试说明。

- 同一份输入的 ZIP 和 XML：三种报告（不加参数、`--detailed`、`--brief`）应逐字节相同。
- 同一批记录换成不同的顺序（正序、反序、随机）：数值、选中的来源、有效数和冲突标记应完全相同。明细行的排列目前只对体重和体成分保证稳定，比较其他明细时按内容而不是行号对比。
- 每个表格标题里的行数应与实际行数一致，三种历史报告文末有【报告结束】。
- 历史分析报告与详细报告的共有表格应逐字相同。
- 在浏览器里用同一份数据生成报告，应与脚本输出一致；唯一允许的差别是「如何调整设置」的提示句。
- 改动统计口径时，在发布说明里写明变化，必要时提升报告格式版本号。

修改脚本后确认它仍有可执行权限（`git ls-files -s history/HealthReport.command` 显示 100755）。

## 快捷指令维护

- 仓库里的 shortcuts/七日健康周报.shortcut 是未签名源文件，用户不能直接安装。Release 附件提供签名成品。
- 源文件中「步数」查询的来源条件保留占位「👇 点此选择你的手表」，由用户自己选择。不要提交绑定了个人设备的版本。
- 只有改动快捷指令后才需要重新签名。签名会把一份副本交给 Apple 验证。
- 签名在 Mac 上用系统自带的 shortcuts 命令完成，输出到新的独立目录，不覆盖旧的签名文件：

```bash
mkdir -p signed
out="$(mktemp -d "$PWD/signed/candidate.XXXXXX")" &&
shortcuts sign --mode anyone \
  --input "shortcuts/七日健康周报.shortcut" \
  --output "$out/7-day-health-report.shortcut" &&
shasum -a 256 "$out/7-day-health-report.shortcut"
```

signed/ 已被 Git 忽略，签名文件只作为 Release 附件，不进入仓库。

修改源文件时可以用 `plutil -lint` 检查格式。发布前确认：没有个人设备名称和健康读数，最后一步是仅本地的「拷贝到剪贴板」，没有结果预览、额外提问或网络动作。

## 发布流程

以下以 vX.Y.Z 表示新版本号。目标是让标签里的文档和下载链接指向它自己的版本，并且 main 上的链接不会长时间指向还没公开的附件。

1. **准备**：`git status`、`git diff --check`，运行上面的一致性检查。逐个暂存需要的文件，不要用 `git add .`。确认没有健康数据、报告、账本或签名成品。
2. **确认版本和附件**：`git tag -l` 和 `gh release list` 中没有 vX.Y.Z。确定要上传的签名文件（快捷指令没改时复用上一版已核验的成品），记下它的 SHA-256。
3. **更新下载链接**：把 README.md 和 shortcuts/README.md 里的两个下载链接改为 vX.Y.Z，检查各目录 README 和命令示例。提交后推送 main，这个提交就是发布目标。
4. **立即创建草稿**（附件名固定为 7-day-health-report.shortcut）：

```bash
gh release create vX.Y.Z signed/candidate.XXXXXX/7-day-health-report.shortcut \
  --target "$(git rev-parse HEAD)" --draft \
  --title "Health Agent Kit vX.Y.Z" --notes-file release-notes.md
```

5. **核对草稿**：`gh release view vX.Y.Z --json assets,targetCommitish` 中附件名、SHA-256 和目标提交都应正确。若附件名变成 default.shortcut，删掉后重新上传。
6. **正式发布**：`gh release edit vX.Y.Z --draft=false --latest`。第 3 步到这里应一次完成，避免 main 上的链接长时间失效。
7. **验证公开下载**：

```bash
curl -fsSL https://github.com/xfeier53/health-agent-kit/releases/download/vX.Y.Z/7-day-health-report.shortcut -o /tmp/public.shortcut
cmp /tmp/public.shortcut signed/candidate.XXXXXX/7-day-health-report.shortcut
curl -fsSL https://github.com/xfeier53/health-agent-kit/archive/refs/tags/vX.Y.Z.zip -o /tmp/kit.zip
unzip -l /tmp/kit.zip
```

快捷指令文件名含中文，macOS 自带的 unzip 解压时可能报错，用 `unzip -l` 列出内容，或用 Finder 解压检查。确认 ZIP 里的 README 下载链接指向 vX.Y.Z。

8. **保留旧版本**：不要删除或修改已有的标签和 Release，不要移动已发布的标签。发现问题时发布新的修订版本。

## 评估 AI 健康账本

修改 agent/HealthAgent.md 或 agent/HealthContext.md 之后，用 [evaluation/](evaluation/README.md) 里的固定脚本检查有没有改善或退化。小改动跑 Core 套件，模板大改或发布前跑 Full 套件。

- 评估只用虚构用户的数据。场景、评分标准和公开结果放在 evaluation/；完整的对话和账本快照留在本地的 evaluation/runs/，已被 Git 忽略。
- 评分标准在一轮测试开始之前冻结。旧结果不覆盖，新实验用新的实验 ID。
- 辅助脚本只用 Python 标准库，不联网，也不调用模型。
- 提交前执行 `python3 evaluation/scripts/evalkit.py selftest`，它会检查公开文件里有没有本机路径、用户名和凭证。

## 隐私与安全

不要提交以下内容：

- Apple 健康导出的原始 ZIP、export.xml 或 export_cda.xml
- 真实用户的健康报告、CSV 或截图
- 私人健康账本
- 个人设备名称、序列号
- 绑定了个人设备的快捷指令和签名成品
- Token、密码和其他凭据

测试、示例和文档截图请使用虚构数据。
