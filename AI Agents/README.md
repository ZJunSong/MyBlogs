# AI Agent 与 Agent Harness 组会报告

PowerPoint 终稿为 [agent-harness-zju.pptx](agent-harness-zju.pptx)，放映版为 [agent-harness-zju.pdf](agent-harness-zju.pdf)。

编辑 [agent-harness-zju.tex](agent-harness-zju.tex) 后，在本目录运行两次 `xelatex agent-harness-zju.tex`，以更新页码和目录链接。逐页备注见 [speaker-notes.tex](agent-harness-assets/speaker-notes.tex)。第 13 页的[工具调用示意图](agent-harness-assets/tool-call-protocol.svg)可编辑，修改后需导出为同名 PNG。

## 复用 ZJU 主题

本工程使用非官方的本地 Beamer 主题 `zju`。将五个 .sty 文件和 assets-zju 文件夹复制到新报告的主文件旁，使用 XeLaTeX 编译。TeX 环境需安装 ctex、Beamer、Moloch 和 TikZ。

    \documentclass[aspectratio=169,10pt]{ctexbeamer}
    \usetheme{zju}

主题默认从 assets-zju 加载浙大校标和校名。封面院系可用 `\zjusetdepartment` 和 `\zjusetdepartmenten` 设置，活动名称可用 `\zjusetevent` 和 `\zjuseteventen` 设置。章节说明使用 `\zjusetsectionnote`。

主题代码基于 Wang Yang（王阳）及贡献者的 HUST Beamer。校标来源、主题许可与改动说明见 [NOTICE.md](NOTICE.md)。
