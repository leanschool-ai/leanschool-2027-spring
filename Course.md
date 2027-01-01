# Lean 4 · 2027 Spring

[中文大纲](./Lean4-Six-Week-Syllabus.md) · [English syllabus](./Lean4-Six-Week-Syllabus.en.md) · [教材](./hitchhikers_guide_2026_lmu_desktop.pdf)

| 讲义 | 课堂代码 | 学生模板 | 教师参考 |
|---|---|---|---|
| [Week 1](./Lean4-Week01-Opening-and-Specifications.md) | [Examples](./Examples/Week01.lean) | [Assignments](./Assignments/Week01.lean) | [Solutions](./Solutions/Week01.lean) |
| [Week 2](./Lean4-Week02-Proofs-and-Verified-APIs.md) | [Examples](./Examples/Week02.lean) | [Assignments](./Assignments/Week02.lean) | [Solutions](./Solutions/Week02.lean) |
| [Week 3](./Lean4-Week03-Algorithms.md) | [Examples](./Examples/Week03.lean) | [Assignments](./Assignments/Week03.lean) | [Solutions](./Solutions/Week03.lean) |
| [Week 4](./Lean4-Week04-State-and-Effects.md) | [Examples](./Examples/Week04.lean) | [Assignments](./Assignments/Week04.lean) | [Solutions](./Solutions/Week04.lean) |
| [Week 5](./Lean4-Week05-Hoare-Logic.md) | [Examples](./Examples/Week05.lean) | [Assignments](./Assignments/Week05.lean) | [Solutions](./Solutions/Week05.lean) |
| [Week 6](./Lean4-Week06-Applications-and-Demo-Day.md) | 源码研讨 | 案例与评审 | 讲义内评分表 |

## 使用方法

1. 前五周的 Lean 文件各自独立，只依赖 Lean 默认导入。复制当周 Assignments 文件到个人项目，在副本中补齐证明。示例、答案和作业含同名定义，不要拼接。第六周案例中的 Mathlib 演示需另用有该依赖的项目。
2. 第一周学习单文件检查与 Lake 项目入口的区别。第二周选定个人或小组仓库。第三周在项目里记录工具链版本和复现命令，尝试接入 CI。第四周交换模型，第五周试评，第六周交最终报告。
3. 学员可用 `lean Week03.lean` 检查单文件。课程模板带有待完成的 sorry，检查通过仍需审查未完成证明。正式提交还要附每周讲义要求的文字分析。讲师单独发题时只分发 Assignments 和练习说明，完整仓库包含参考解。
4. 第五周的 [Hoare 框架](./Library/Hoare.lean) 已嵌入作业和答案。课堂先读 Examples 的执行证据，再打开 Assignments 练习 Hoare 规则。loopVC 用于确定性更新组成的循环。教材专用 vcg 通过第 150 页示例阅读。
5. 本仓库为课程材料和独立 Lean 源文件，未配置统一 Lake 工程。结课项目应提交自己的构建配置。新增代码仅经静态审阅，尚未编译验证。
