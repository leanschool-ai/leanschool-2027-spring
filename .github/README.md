# Lean School · 2027 Spring

**Formal Verification with Lean 4｜六周在线形式化验证课程**

从一个钱包问题开始：余额为 2 时，取走 2 和取走 5 都可能返回 0。程序怎样区分成功清零和余额不足？怎样证明所有合法请求都能成功，同时拒绝透支？

六周里，你将用 Lean 4 把需求写成可检查的命题，逐步验证账户、交易流水、转账和循环。在 Demo Day，你将现场引入一个错误，展示证明能发现什么，以及规格还遗漏了什么。

[中文课程大纲](../Lean4-Six-Week-Syllabus.md) · [English syllabus](../Lean4-Six-Week-Syllabus.en.md) · [讲义、练习与参考解索引](../Course.md) · [教材 PDF](../hitchhikers_guide_2026_lmu_desktop.pdf)

## 开始学习

适合熟悉一门编程语言、函数、递归和基本逻辑的学员，无需 Lean 经验。每周预计投入 7–9 小时。前五周各有两次 90 分钟直播和一次 90 分钟带练。第六周安排案例研讨、工程工作坊与 Demo Day。

1. 安装 Lean 4 和 VS Code 的 Lean 4 扩展。获取仓库访问权限后，克隆课程材料。
2. 在 VS Code 中打开仓库，阅读[第一周讲义](../Lean4-Week01-Opening-and-Specifications.md)，打开 [Week01 示例](../Examples/Week01.lean)，在 Infoview 中观察每一步的目标。
3. 复制当周作业到个人目录，补全证明。以下命令以第一周为例。

```sh
git clone https://github.com/leanschool-ai/leanschool-2027-spring.git
cd leanschool-2027-spring
mkdir -p practice
cp Assignments/Week01.lean practice/Week01.lean
lean practice/Week01.lean
```

首次运行模板会看到 `sorry` 警告。提交前检查每个目标，移除占位证明，并按讲义附上反例或文字分析。前五周的 Lean 文件可单独检查，仓库根目录没有统一的 Lake 工程。示例、模板与参考解包含同名定义，请分别打开。

## 每周导航

| 周次 | 学习重点与讲义 | 实践任务 |
|---|---|---|
| 01 | [Opening、类型与形式化规格](../Lean4-Week01-Opening-and-Specifications.md) | [区分提款成功与失败](../Assignments/Week01.lean) |
| 02 | [交互式证明与类型约束](../Lean4-Week02-Proofs-and-Verified-APIs.md) | [证明更新保持原有上限](../Assignments/Week02.lean) |
| 03 | [递归算法与规则归纳](../Lean4-Week03-Algorithms.md) | [验证树镜像与流水总额唯一性](../Assignments/Week03.lean) |
| 04 | [副作用与状态转换](../Lean4-Week04-State-and-Effects.md) | [实现 StateM 存款，证明转账守恒与失败原子性](../Assignments/Week04.lean) |
| 05 | [Hoare 逻辑与循环不变量](../Lean4-Week05-Hoare-Logic.md) | [验证变量交换与批量入账](../Assignments/Week05.lean) |
| 06 | [工业应用与 Demo Day](../Lean4-Week06-Applications-and-Demo-Day.md) | [分析 Dalek、Cedar 和 Lynx 的验证边界](../Lean4-Software-Verification-Cases.md) |

主教材为 *The Hitchhiker’s Guide to Logical Verification*（2026 LMU Desktop Edition）。阅读页码见各周讲义。第五周使用[简化 Hoare 框架](../Library/Hoare.lean)，已内嵌在作业中。Dafny 和 F* 仅用于课堂对照，无需安装。

## 结课项目与评分

可独立完成或 2–3 人组队。第二周确定选题，第三周提交提案和两条定理声明，第四周完成原型与首个证明，第五周交换仓库试评，第六周提交最终评审并展示。

| 项目 | 权重 |
|---|---:|
| 前五周作业，每周 6% | 30% |
| 前五周带练，每周 2% | 10% |
| 案例分析与同伴评审，各 5% | 10% |
| 结课项目 | 40% |
| Demo Day | 10% |

每组展示 12 分钟。请准备可复现的项目仓库、核心定理、一次错误注入演示和一页验证范围说明。详见[交付清单与评分表](../Lean4-Week06-Applications-and-Demo-Day.md)。
