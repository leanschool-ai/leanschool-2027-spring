# 第四周｜副作用与状态验证：转账失败后，钱去了哪里？

[课堂代码](./Examples/Week04.lean) · [作业模板](./Assignments/Week04.lean) · [讲师参考解](./Solutions/Week04.lean)

**带练提交（总评 2%）**　入账失败前后的状态表。课堂产出 1 分，解释理由或修正过程 1 分。独立于课后作业评分。

[课程大纲](./Lean4-Six-Week-Syllabus.md) · [教材](./hitchhikers_guide_2026_lmu_desktop.pdf)（页码按印刷版）

本讲 Lean 示例未在本地编译。课堂代码顺序使用，作业模板与参考解二选一。

**阅读**　第 7 章第 99–111 页，精读 §§7.1–7.6，选讲 §§7.7–7.9。复习 §6.3，阅读 §§9.1–9.4（第 131–136 页），选读 §§9.5–9.6。

本周要交付一个带失败路径的双账户模型。课堂用 Lean 默认导入，前后代码顺序使用。目标是区分错误报告、可观察状态与真正的存储回滚。

## 直播一｜效果如何组合（90 分钟）

### 00–15 分钟 · 先扣款，再失败

投屏：甲 8、乙 2，甲向乙转 3。甲扣款成功，但乙拒绝入账。请分别扮演客户端、审计员、程序员，回答看到了什么。客户端可能只看到错误，审计员要知道最终余额，程序员需要知道哪一步改变了状态。

### 15–35 分钟 · 从纯值到顺序计算

```lean
def debit (b a : Nat) : Except String Nat :=
  if a ≤ b then .ok (b - a) else .error "insufficient"

def twice (b a : Nat) : Except String Nat := do
  let b₁ ← debit b a
  debit b₁ a

#eval twice 8 3
#eval twice 5 3
```

第一例成功剩 2。第二例第一次得到 2，第二次失败。函数没有返回中间余额。请学生将函数体改成 `debit b a >>= fun b₁ => debit b₁ a`，圈出后续计算何时被跳过。

板书 Monad 三定律，按相同可观察行为理解等号。让学生用同一组成功与失败输入解释每一条。

| 等式 | 重构意义 |
|---|---|
| `pure x >>= f = f x` | 已有值可直接传给后续步骤 |
| `m >>= pure = m` | 原样包回结果不会改变行为 |
| `(m >>= f) >>= g = m >>= (fun x => f x >>= g)` | 可以重新分组，不能随意交换执行顺序 |

`Monad` 提供操作接口，满足定律还需相应证据。Option 适合只关心是否成功，Except 保留错误原因。请举出“拒绝原因会改变前端处理”的例子。

### 35–65 分钟 · StateM 与两种返回类型

```lean
def spendOne : StateM Nat Unit := do
  let b ← get
  set (b - 1)

#eval spendOne.run 8

def keepDebit : StateM Nat (Except String Unit) := do
  spendOne
  pure (.error "credit failed")

#eval keepDebit.run 8

def hideState (b : Nat) : Except String (Unit × Nat) :=
  .error "credit failed"
```

第一例返回单位值和 7。第二例产生错误值，同时返回 7，因为外层 StateM 的结果仍包含状态。第三个接口失败时没有位置返回余额。没有返回状态不代表外部写入已撤销。提问：如果数据库已经提交扣款，隐藏返回值能恢复它吗？

### 65–90 分钟 · 非确定性与遍历

把入账服务的可能响应列为成功、拒绝、超时。画出每个后继状态。安全性质要求所有允许的后继都满足不变量；找到一条成功路径只说明存在这样的运行。结合 §7.9 讨论遍历交易列表：首笔失败后立刻停止、收集所有错误、整批回滚，三种语义需要分别写规格。

离场题：若第一笔成功第二笔失败，哪种接口能表达“保留第一笔”？答案应明确指出状态放在哪里、谁能读取，而不能仅回答 Monad 名称。

## 直播二｜从执行规则到不变量（90 分钟）

### 00–25 分钟 · 大步语义

从初态 x=2、y=0 执行 `x := x + 1; y := x`。请学生补中间状态并解释为什么 y=3。板书 ⟨S,σ⟩ ⇓ σ′，表示一次终止的执行。

| 语句 | 构造执行证据需要什么 |
|---|---|
| 赋值 | 在旧状态计算表达式，更新一个变量 |
| 顺序 | 前半段的终态同时是后半段的初态 |
| 条件 | 守卫的真假及所选分支的执行证据 |
| 循环 | 守卫为假直接结束，或执行一次循环体后继续执行 |

追问：无限循环没有终态，能由此推出它返回错误吗？不能。小步语义还能描述每一步及无限执行。用确定性解释同一初态和语句为何不应得出两个不同终态，注意确定性本身不保证终止。

### 25–55 分钟 · 用一个可观察模型描述转账

本课固定甲向乙转账，same=true 表示请求的目标实际上也是甲，按业务规则拒绝。允许零金额，错误优先级依次为同账户、余额不足、入账拒绝。creditOK 模拟入账检查，不执行真实 IO。

```lean
structure Wallet where
  src : Nat
  dst : Nat
  deriving Repr, DecidableEq

inductive Failure where
  | sameAccount | insufficient | refused
  deriving Repr, DecidableEq

abbrev Outcome := Except Failure Unit × Wallet

def transfer (w : Wallet) (a : Nat) (same creditOK : Bool) : Outcome :=
  if same then (.error .sameAccount, w)
  else if a ≤ w.src then
    if creditOK then (.ok (), ⟨w.src - a, w.dst + a⟩)
    else (.error .refused, w)
  else (.error .insufficient, w)

#eval transfer ⟨8,2⟩ 3 false true
#eval transfer ⟨8,2⟩ 3 false false
#eval transfer ⟨8,2⟩ 9 false true
#eval transfer ⟨8,2⟩ 1 true true
```

让学生分别标出状态、操作参数、环境响应和观察结果。拒绝分支显式交回 w，因此可以陈述失败原子性。这里建模的是一次不可分割的操作，无法从中推出真实并发数据库具有相同保证。

### 55–75 分钟 · 规则归纳

```lean
def total (w : Wallet) := w.src + w.dst

inductive Reach (start : Wallet) : Wallet → Prop where
  | init : Reach start start
  | next {w : Wallet} (prev : Reach start w)
      (a : Nat) (s c : Bool) : Reach start (transfer w a s c).2

theorem allSteps (start w : Wallet) (path : Reach start w)
    (preserve : ∀ x a s c, total (transfer x a s c).2 = total x) :
    total w = total start := by
  induction path with
  | init => rfl
  | next prev a s c ih => exact (preserve _ a s c).trans ih
```

把第三周 Total 的推导树换成 Reach。前一段历史给出 ih，最后一步给出 preserve，两条等式通过传递性拼接。课堂上刻意留下 preserve 作为参数，作业负责真正证明它。

### 75–90 分钟 · 评审规格

“总余额不变”能排除把钱转错方向吗？不能。要求每组为成功路径再补两条字段等式。再讨论总是拒绝的实现如何通过守恒和失败不变，提出余额充足且入账检查通过时必须成功的性质。

## 在线带练｜故障注入（90 分钟）

1. **0–20 分钟**　两人分别写出四次 #eval 的余额与错误码，再对照程序。增加恰好取完和零金额两组。
2. **20–40 分钟**　把 refused 分支的状态替换为 ⟨w.src - a, w.dst⟩。用 8、2、3 得到总额 7，指出钱在哪个分支丢失。
3. **40–65 分钟**　恢复代码，先证明不区分成功失败的总额守恒。用 unfold 展开后分支，原状态分支用 rfl，成功分支利用未透支的条件处理自然数减法。
4. **65–90 分钟**　交换角色，写出失败不变证明并用 allSteps 消去 preserve 参数。互评哪些结论依赖同账户策略，哪些只依赖守恒。

## 作业｜Week04.lean

直接使用页首模板，保留课堂 Wallet、transfer 与 Reach 定义。以下四项共 10 分，折合总评 6%。

### A · StateM 编程（2 分）

用 do、get、set 定义 deposit，使初始余额 b 增加 a。对任意 b、a 证明运行后的状态为 b+a。先手算 `(deposit 3).run 8`，解释为何使用第二个投影。若只返回 b+a 却没有 set，运行后的状态仍为 8。

### B · 三条互补的转账定理（各 2 分）

| 定理 | 要求 | 它能排除什么 |
|---|---|---|
| posted | 不同账户、资金充足且入账通过时，必须成功并按方向更新两个余额 | 总是失败、转错方向 |
| conserve | 任意请求的总余额保持 | 无故增发或丢失金额 |
| atomic | 任意失败结果的可观察状态等于初态 | 扣款后失败却不恢复 |

先对 same、creditOK 分类，再按金额是否充足拆分。若守恒目标还含自然数减法，检查上下文里是否保留了 a ≤ w.src。若成功分支仍有错误假设，寻找 Except.ok 与 Except.error 的构造器矛盾。

### C · 错误路径与反例（2 分）

补全同账户、余额不足、入账失败三种检查（1 分）。给出反向转账仍守恒的具体输入与错误输出，说明当前模型无法保证什么（1 分）。选做：用 allSteps 和 conserve 推出有限序列守恒。

<details><summary>讲师讲评</summary>

8 和 2 之间转 1，错误输出 9 和 1 也守恒，posted 要求的是 7 和 3。只报告错误还不能推出余额未变，atomic 必须检查第二个投影。完整代码见页首参考解。

</details>

**项目里程碑 2**　提交可执行原型、状态模型和第一个已完成的核心证明。纯函数组改用表示不变量。互评时标明每条性质覆盖一次操作还是任意操作序列。下周将“每步保持”用于循环。
