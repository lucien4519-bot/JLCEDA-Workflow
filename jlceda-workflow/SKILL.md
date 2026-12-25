---
name: jlceda-workflow
description: 嘉立创 EDA 专业版（EasyEDA Pro）电路板设计与审查工作流。用于桥接后台启停、原理图核对、PCB 板框与安装孔、主器件预布局确认、位置锁定、差分与电源走线、投板检查及样机验证。
agent_created: true
---

# 嘉立创 EDA Workflow · 1.0.0

区分离线咨询、只读评审、联机修改、桥接管理。只执行请求阶段。先查目标项目说明、设计与安全约束、版本及已有模块。参数缺失时先问最影响下一步的一件事。

1. 按需联机。先读 [E01–E04](references/eda-connection.md)。分别验证后台、窗口和工程，写前核对授权范围及备份。离线不启服务，启停任务只报告状态。
2. 读 [通用规则及 G0](references/design-rules.md)，按 [设计记录](assets/design-template.md) 记录机械基准、工况和约束出处，不照搬其他板卡数值。
3. 按 [G1](references/schematic.md) 校核引脚、最坏工况、故障状态、网表和 ERC。
4. 按 [G2](references/placement.md) 只预摆主要器件与接口，给出等比例图、临时用途标注、电流去回箭头及布局理由。提交图版即停，等用户明确确认。禁止提前全件摆放或布线。确认后锁定并回读位置、角度、板面与锁定状态。变更固定对象必须重新确认。
5. 安排余件后核对锁定清单，按 [G3](references/routing.md) 检查载流瓶颈、去耦、差分和回流。
6. 按 [G4–G5](references/verification.md) 检查保存后的工程及实际制造包，用 [复核记录](assets/review-template.md) 报告证据。检查不到写未验证。只读审查不得改板。未授权不上传、不下单、不接电，设计审查不等于安规放行。
