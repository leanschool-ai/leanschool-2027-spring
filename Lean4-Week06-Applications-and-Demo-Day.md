# 第六周｜工业应用研讨、工程审查与 Demo Day

[课程大纲](./Lean4-Six-Week-Syllabus.md) · [教材](./hitchhikers_guide_2026_lmu_desktop.pdf)（页码按印刷版）

本讲 Lean 示例未在本地编译。本周提交案例分析和项目评审，无独立 Lean 作业模板。

本周不增加新的必修证明策略。目标是让另一组同学能从 README 找到核心定理，复述其假设，指出它与实际程序之间的关系，并重现一个值得讨论的错误。

**课前准备（45 分钟）**　每人读一个主案例，打开所列源码，在定理中分别标出输入、前提、结论。回顾第 5、6 章的归纳，第 7、9 章的效果和语义，第 10 章的契约，第 12 章的证明基础。讲师给每组分配一位实现者、一位规格审查者和一位提问者，小组人数不足时合并角色。

## 直播一｜三个项目，三种证据（90 分钟）

**00–10 分钟**　在白板画出“运行的程序、Lean 中的对象、检查过的性质”三个框。每一组负责画箭头并标明箭头的依据。**10–30 分钟**读 Dalek，**30–55 分钟**读 Cedar，**55–75 分钟**读 Lynx，**75–90 分钟**比较结论。

| 项目 | Lean 检查的对象 | 如何连接实际软件 | 对应教材 |
|---|---|---|---|
| [curve25519-dalek](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify) | Rust 函数翻译后的定义 | Aeneas 提取 | 第 5、12 章 |
| [Cedar](https://github.com/cedar-policy/cedar-spec) | 可执行的授权语义 | 与 Rust 进行随机差分测试 | 第 6、9、10 章 |
| [Lynx](https://github.com/josevalim/lynx) | 函数与并发进程模型 | 源语言中的性质声明与翻译器 | 第 5、7、9 章 |

### 1 · curve25519-dalek：如何从机器整数得到数学保证？

[项目说明及开发迁移通知](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/README.md) · [信任假设](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/site/details.md#L101-L130) · [函数状态表](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/status.csv) · [add_spec](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/Curve25519Dalek/Specs/Backend/Serial/U64/Field/FieldElement51/Add.lean#L22-L35)

curve25519-dalek 是 Rust 椭圆曲线运算库。验证项目使用 Aeneas 将选定的 Rust 实现翻译为 Lean 定义，再由人写规格和证明。原仓库注明后续开发已迁移到 [dalek fork](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-fork/)。本例对应原仓库快照。

**先读定理。** 串行 64 位后端的 FieldElement51 使用五个 U64 分量表示一个域元素。对每个下标 i，假设两个输入分量均小于 2⁵³。add_spec 保证调用成功，每个结果分量等于对应输入的数学和，并且小于 2⁵⁴。此步没有做模约减。实现调用 add_assign，外层证明展开 add 后用 step* 复用已导入的[底层规格](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/Curve25519Dalek/Specs/Backend/Serial/U64/Field/FieldElement51/AddAssign.lean)。

**再看边界。** 要把结论用于 Rust，需确认提取的代码版本、后端、翻译语义和前提。该定理没有证明所有调用处都符合输入上界，也没有证明恒定时间、抗侧信道或完整协议的安全性。

**Lean 练习（第 2、3 周）** 先证明单个分量的上界，再讨论机器加法与数学加法之间还缺哪一步。

```lean
import Mathlib
example (x y : Nat) (hx : x < 2^53) (hy : y < 2^53) :
    x + y < 2^54 := by
  omega
```

答案要点：还需将实际机器运算关联到自然数运算，排除溢出，并证明数组访问有效。若把输出上界收紧为 2⁵³，取 x = y = 2⁵² 即得反例。

### 2 · Cedar：如何让一份规格同时服务于证明和测试？

[仓库结构](https://github.com/cedar-policy/cedar-spec/blob/b182068fb59ab06789b565e177156b7abceeafce/README.md) · [可执行授权器](https://github.com/cedar-policy/cedar-spec/blob/b182068fb59ab06789b565e177156b7abceeafce/cedar-lean/Cedar/Spec/Authorizer.lean) · [授权定理](https://github.com/cedar-policy/cedar-spec/blob/b182068fb59ab06789b565e177156b7abceeafce/cedar-lean/Cedar/Thm/Authorization.lean#L67-L125) · [Rust 差分测试入口](https://github.com/cedar-policy/cedar-spec/blob/b182068fb59ab06789b565e177156b7abceeafce/cedar-drt/fuzz/fuzz_targets/abac.rs#L26-L71)

Cedar 是授权策略语言和引擎。它根据主体、动作、资源、上下文、实体及策略，决定是否允许请求。这里分析的是 Cedar 语言和授权器，不能将结论推广到整个 AWS IAM。

**课堂投票。** Alice 是文档编辑者，命中一条允许编辑的策略。文档被冻结，同时命中一条禁止编辑的策略。结果是什么？撤掉禁止策略后呢？两条都撤掉呢？

| 命中 permit | 命中 forbid | 决策 | 对应 Lean 定理 |
|---|---|---|---|
| 是 | 是 | Deny | forbid_trumps_permit |
| 是 | 否 | Allow | allowed_iff_explicitly_permitted_and_not_denied |
| 否 | 否 | Deny | default_deny |
| 否 | 是 | Deny | forbid_trumps_permit |

**两类证据。** Lean 中的 isAuthorized 是可执行规格。定理对模型内任意请求、实体和策略成立。测试框架另外生成输入，通过 FFI 调用 Lean，引入同一输入下的 Rust 结果做比较。这样能发现实现与模型的偏差，未覆盖的输入仍可能存在差异。如果业务方漏写冻结策略，即便两个引擎一致，实际授权仍可能违背业务需求。

**Lean 练习（第 2、5 周）** 用两个 Bool 表示是否命中两类策略，定义 permit && !forbid。证明 forbid 为 true 时结果为 false。将实现改成 permit || !forbid，找出一个反例。提醒学生，这里省略了表达式求值、错误诊断和策略 ID。

### 3 · Lynx：怎样把 Lean 证明放进 Erlang / Elixir 项目？

[设计与限制](https://github.com/josevalim/lynx/blob/7ba318fbb9939967e9b0d0fcc33a2a9992ac6e76/README.md) · [Lynx 接口](https://github.com/josevalim/lynx/blob/7ba318fbb9939967e9b0d0fcc33a2a9992ac6e76/lib/lynx.ex) · [列表反转](https://github.com/josevalim/lynx/blob/7ba318fbb9939967e9b0d0fcc33a2a9992ac6e76/examples/reverse.exs#L8-L42) · [并发服务器](https://github.com/josevalim/lynx/blob/7ba318fbb9939967e9b0d0fcc33a2a9992ac6e76/examples/concurrency/server.exs#L50-L65)

Lynx 是验证工具。开发者在源语言中写 law，requires 描述假设，ensures 描述目标，证明块里写 Lean。工具把函数和性质翻译并组装成 Lean 定理，由 Lean 内核检查。普通函数直接映射为 Lean 函数，进程、消息与调度则使用显式状态转换模型。

**案例 A · 无限输入域上的弱规格。** reverse_empty 证明空输入时原样返回累加器。reverse_list 用归纳法证明两个正规列表输入产生正规列表输出。若实现永远返回累加器，两条性质仍成立！这说明覆盖所有满足前提的输入，也可能遗漏核心功能。

**案例 B · 有限输入域上的所有运行。** server.exs 中的客户端依次发送元素并收集翻倍结果。double_all_doubles 只允许 n ∈ {0,1,2}，分别映射到 []、[1,2]、[3,4,5]。证明按 n 分类，再用 lynx_check 检查每个输入在模型中的所有运行，比较并发结果与顺序函数。不能据此宣称覆盖任意长度的列表。项目仍处早期，翻译器、运行时模型与内建函数支持范围都影响结论。

**Lean 练习（第 3、4 周）** 给反转函数补足规格：对于所有正规列表 xs 和 acc，结果应等于 reverse(xs) ++ acc，其中右侧使用独立的数学列表反转。用 xs = [1,2]、acc = [3] 检查错误实现。正确结果是 [2,1,3]。

### 课堂代码｜把三个案例缩小到一条性质

以下练习只使用 Lean 默认导入，独立于上文 Mathlib 片段。每次先让学员猜测是否存在错误实现，再看证明。

```lean
def allow (permit forbid : Bool) : Bool := permit && !forbid

theorem forbidWins (p : Bool) : allow p true = false := by
  cases p <;> rfl

theorem denyByDefault (f : Bool) : allow false f = false := by
  rfl

example : allow true false = true := by rfl

def fakeRev (xs acc : List Nat) := acc
example (acc : List Nat) : fakeRev [] acc = acc := by rfl
example : fakeRev [1,2] [3] ≠ [2,1,3] := by decide
```

**讲师追问**

- 若把 allow 换成永远返回 false，前两条定理仍成立。哪一行拦住了它？第三条正例。请学员将它与第一周的空真现象联系起来。
- fakeRev 甚至能返回类型正确的列表。若只证明它返回列表，会遗漏哪个需求？请回到第三周的拼接引理，写出任意累加器下的行为。
- 若 Dalek 的数学上界定理已经成立，为什么仍需读取底层规格？因为调用点需要满足输入约束，数学等式还要与实际机器表示对应。

**小组白板答案**　Dalek 的箭头是提取和翻译，需信任相关语义。Cedar 的箭头是同输入比较，测试未穷尽所有程序行为。Lynx 同时依赖函数翻译和进程模型，输入范围与调度范围要分别说明。三种方法都需要人判断规格是否表达了真实需求。

## 直播二｜工程工作坊（90 分钟）

- **25 分钟 · 可复现构建**　从干净检出运行 `lake build`，确认项目入口导入全部交付模块。在 GitHub Actions 中复用构建命令，演示修改实现后证明如何失效。
- **25 分钟 · 证明审查**　检查核心定理声明、`#print axioms` 输出和依赖。区分正常使用的逻辑公理和绕过证明的自定义假设。构建通过仍需单独排查 `sorry` 和 `admit`。
- **15 分钟 · AI 辅助证明**　对照原始需求和建议稿，找出被悄悄增加的前提或弱化的结论。要求学生解释关键引理并交由 Lean 检查。
- **25 分钟 · 交叉彩排**　伙伴组挑一个边界输入或提出一种错误实现，报告组现场判断现有规格能否排除它。

### 讲师演示｜从一次失败的审查开始

给出团队宣传语：“我们的程序已证明不会丢钱。”让全班在一分钟内列出需要补齐的量词。随后打开第四周的 conserve 与 allSteps，逐项确认哪些条件由程序固定，哪些由调用者保证，哪些根本没有建模。

**示范改写**：“对模型中的任意两个自然数余额、金额和环境标记，一次 transfer 前后余额之和相同。对 Reach 描述的任意有限操作序列，这一性质仍成立。模型未涉及数据库提交、崩溃或并发写入。”

### 可复现性演练

项目使用 Lake 时，在项目根目录执行以下步骤。把最后一行对应的模块替换为实际交付文件。只运行默认构建可能遗漏未导入的文件。

```sh
git rev-parse HEAD
lake build
lake env lean Main.lean
```

在导入核心定理的 Lean 文件中写 `#print axioms conserve`，或换成实际的完整定理名。若出现 sorryAx，追溯依赖并补完证明。对 propext、Quot.sound、Classical.choice 等逐项说明是否使用及其作用。检查定理的前提和程序定义仍然必不可少。

**分组排错卡**

| 现象 | 第一项检查 | 应保留的证据 |
|---|---|---|
| 同伴构建失败 | 工具链、依赖版本、入口模块 | 提交版本、最小命令和首条错误 |
| 改错代码后构建仍成功 | 被改函数是否为定理实际引用的定义 | 引用路径与具体反例 |
| 定理只在增加假设后通过 | 新假设是否排除了真实用户 | 一组被排除但业务允许的输入 |
| 证明脚本失败但找不到反例 | 是定义展开方式改变，还是命题确实变假 | 失败目标或替代证明 |

## 实践作业｜一页案例分析与同伴评审

任选一个案例，提交 400–600 字分析和一张关系图。必须引用一个固定版本的源码链接。按以下顺序组织内容。

1. 指出被验证的函数或模型，用自然语言重述一条真实定理。
2. 画出程序进入 Lean 的路径，分别标注证明、测试、翻译和人工假设。
3. 设计一个仍可通过现有性质的错误实现，或一项超出输入范围的请求。
4. 提出一条更强的规格或补充测试，说明新增证据仍有哪些限制。
5. 用同一方法审查同伴项目，留下一个具体可执行的修改建议。

<details><summary>参考分析提纲 · Cedar</summary>

选 forbid_trumps_permit。对授权模型中的任意请求、实体和策略，只要命中禁止策略，结果就应为拒绝。先检查该定理是否真的量化到所有这些对象，再定位 Rust 比较入口。若生产实现遇到 permit 就提前返回，构造同时命中 permit 和 forbid 的请求，可与 Lean 参考实现产生分歧。若业务方从未配置禁止规则，两个实现仍可能一致。补充按冻结文档场景编写的业务验收测试，单独检查策略集合能否表达冻结要求。

</details>

**计分**　案例分析占课程总评 5%，其中准确复述定理 2 分、说明证据路径 1 分、反例与改进 2 分。同伴互评占总评 5%，其中可复现记录 2 分、规格审查 2 分、明确建议 1 分。本周不再额外计一次周作业。第五周互审是草稿，只按第六周最终评审记录计一次分。

## Final Project｜结课项目

| 方向 | 推荐题目 | 最小验证目标 |
|---|---|---|
| 钱包与状态机 | 双账户转账 | 成功守恒，失败余额不变 |
| 数值计算 · Dalek 启发 | 有界整数加法 | 结果等于数学和，且不超过表示范围 |
| 授权 · Cedar 启发 | Mini Cedar | 默认拒绝、禁止优先，并给出可授权的正例 |
| 并发 · Lynx 启发 | 简化消息处理器 | 明确输入和调度范围，证明结果符合顺序规格 |
| 纯函数与算法 | 插入排序或表达式编译器 | 有序且保留元素，或编译前后求值一致 |

**交付清单**　提交含 Lean 源码、工具链和依赖配置的仓库，README 写明需求、规格、假设、核心定理位置、构建命令及局限。另附演示材料和可复现的错误版本或变更说明。主分支必须能构建，交付证明不留占位符，不得自行引入公理绕过证明。若结论仅覆盖模型，须说明与实际实现的关系。

## Demo Day｜现场展示与答辩

建议安排 2–3 小时。每组 12 分钟，按组数安排场次。以 10 组为例，开场 5 分钟、展示 120 分钟、中场休息 10 分钟、总结 15 分钟，共 150 分钟。

| 时长 | 展示内容 |
|---|---|
| 1 分钟 | 用一个具体输入说明软件需求及可能的错误 |
| 2 分钟 | 解释形式化规格、前提和范围 |
| 2 分钟 | 展示函数、状态机或执行关系 |
| 2 分钟 | 讲解一个关键引理、归纳步骤或循环不变量 |
| 2 分钟 | 现场运行 Lean，注入错误，展示证明失败或暴露弱规格 |
| 3 分钟 | 说明未覆盖风险并回答问题 |

### 每组最后一页


请各组用四句话说明自己的证据。

1. 我们对哪些输入、状态和运行作出保证？
2. Lean 实际检查了哪个定理？写出前提与结论。
3. 定理中的程序怎样连接到实际运行的代码？哪些环节用了翻译、差分测试或人工审查？
4. 给出一个仍可能通过现有证明的错误实现，或一项明确未覆盖的风险。

互评时优先检查规格是否足够强，以及结论有没有超出模型。能明确说出证明的适用范围，是本节课的核心目标。

### 展示前检查表

- [ ] 讲师确认展示顺序、共享权限与计时员，准备断网时的本地截图或录像。
- [ ] 每组标记可复现版本，排练正常构建、错误注入和恢复。错误版本与提交主版本分开。
- [ ] 评审者在 2 分钟内找到核心定理，能给出一个满足前提的输入。
- [ ] 分组成员各自解释一处关键证明或假设，演示中给听众留出阅读目标的时间。

### Demo Day 评分表

| 项目 | 总评分值 | 满分依据 |
|---|---:|---|
| 结课项目 · 规格 | 10 | 输入、失败条件和正向行为完整，能排除弱实现 |
| 结课项目 · 证明 | 15 | 核心定理闭合，能解释关键引理和依赖 |
| 结课项目 · 复现 | 5 | 另一组按 README 成功检查同一版本 |
| 结课项目 · 风险 | 10 | 区分模型与部署，给出具体反例与限制 |
| 展示 · 清晰度 | 3 | 用一组输入贯穿需求、实现和定理 |
| 展示 · 错误注入 | 4 | 可重现错误，准确判断证明失败或规格不足 |
| 展示 · 答辩 | 3 | 能解释前提、未覆盖情形和新增验证义务 |

### 结束语与个人复盘

最后 15 分钟，5 分钟让各组交换“我原本以为已证明……现在能准确保证……”两句话，5 分钟回顾从类型到不变量、再到执行语义的路线，5 分钟提交个人复盘。每人写出一条最有用的证明技巧、一次被反例改变的设计和一项仍希望验证的性质。

## 考核与反馈

| 项目 | 权重 | 评价依据 |
|---|---:|---|
| 第 1–5 周作业 | 30% | 每周 6%，考查规格、证明和边界例子 |
| 实践与案例研讨 | 20% | 课堂带练 10%，案例分析与项目互审各 5% |
| 结课项目 | 40% | 规格合理性 10%，核心证明 15%，可复现性 5%，验证边界与错误分析 10% |
| Demo Day | 10% | 演示清晰度、错误注入与答辩 |

**结课检查**　现场请另一组只看 README 找到核心定理并复现构建，再用自己的话复述保证范围。若复述与团队原意不同，优先检查需求、定理和文档是否一致。
