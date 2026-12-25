# 嘉立创 EDA Workflow

面向嘉立创 EDA 专业版的个人 AI 设计工作流，非官方插件。把关键器件位置确认放在全件布局之前，让每次审查都能追溯到图版、位号、规则和实测证据。

## 安装

下载本仓库 ZIP 并解压，将内层 `jlceda-workflow` 文件夹整个复制到 `~/.workbuddy/skills/`，确认 `jlceda-workflow/SKILL.md` 只有一层技能目录。新会话中选择该技能，或明确要求按 `jlceda-workflow` 执行。升级前先备份旧版，避免覆盖个人修改。

## 怎么用

- **离线评审**：“只审查这份原理图的供电、复位和引脚映射，不改文件。”
- **预布局**：“只做 G2-A。先画板框与安装孔，标出主要接口、电流去回方向和临时用途丝印，出图后等我确认。”
- **交付检查**：“按 G4 对照源工程和制造文件；把未执行的检查单独列出。”

[工作流入口](jlceda-workflow/SKILL.md) · [联机说明](jlceda-workflow/references/eda-connection.md) · [三级规则](jlceda-workflow/references/design-rules.md)

## 联机边界

技能提供操作规则，不内置 EDA 客户端、第三方桥接服务或账号。离线使用不需要桥接。联机需自行安装兼容集成并授权；Windows 旧版 Bridge 提供独立的 Status、Start、Stop 批处理入口，依赖本机 Node.js、Windows PowerShell 5.1 和既有 easyeda-api。V2 不使用这些脚本。脚本执行前请检查来源。停止服务会断开桥接，不会关闭 EDA。

自动检查不能代替实物、专业安规审核或人工投板签核。请勿在公开问题中附带令牌、私有工程或客户资料。
