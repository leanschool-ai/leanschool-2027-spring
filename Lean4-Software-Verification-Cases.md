# Lean 4 如何验证真实软件
六周课程 · 第五周对照演示与第六周案例研讨｜2026-12-16

读源码时先圈出定理里的输入、前提和结论，再追踪 Lean 定义与实际软件之间的连接。下文按固定提交阅读源码，未重新构建三个仓库。练习为教学改编。

## 第五周 · 8 分钟语言对照

安排在 Hoare 三元组之后。只读一个例子，不安装额外工具。需求是自然数减法，调用者保证 y ≤ x，返回值 r 满足 r + y = x。

**Dafny** 用方法契约分别表达调用者和实现者的责任。[契约教程](https://dafny.org/dafny/OnlineTutorial/guide)

```dafny
method Subtract(x: nat, y: nat) returns (r: nat)
  requires y <= x
  ensures r + y == x
{
  r := x - y;
}
```

**F\*** 把约束写进参数与返回值的精化类型。[F* 教材](https://fstar-lang.org/tutorial/book/intro.html)

```fstar
let subtract (x:nat) (y:nat{y <= x})
  : r:nat{r + y == x} = x - y
```

**回到 Lean 4**，让学生指出两处约束分别对应哪个参数和哪个证明。

```lean
def subtract (x y : Nat) (h : y ≤ x) : {r : Nat // r + y = x} :=
  ⟨x - y, Nat.sub_add_cancel h⟩
```

追问：删除前提后，取 x = 2，y = 5。Lean 的自然数减法得到 0，等式为什么失败？以上为课堂示例，未运行。

## 第六周 · 60 分钟应用案例研讨

安排在 Demo Day 前的工程工作坊。5 分钟介绍读法，三个案例各 15 分钟，最后 10 分钟互审项目。课堂只需浏览源码和编辑 Lean 文件。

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

## Demo Day · 每组最后一页

请各组用四句话说明自己的证据。

1. 我们对哪些输入、状态和运行作出保证？
2. Lean 实际检查了哪个定理？写出前提与结论。
3. 定理中的程序怎样连接到实际运行的代码？哪些环节用了翻译、差分测试或人工审查？
4. 给出一个仍可能通过现有证明的错误实现，或一项明确未覆盖的风险。

互评时优先检查规格是否足够强，以及结论有没有超出模型。能明确说出证明的适用范围，是本节课的核心目标。

