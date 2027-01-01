# 第一周｜从一次提款到第一个 Lean 4 证明

[课堂代码](./Examples/Week01.lean) · [作业模板](./Assignments/Week01.lean) · [讲师参考解](./Solutions/Week01.lean)

**带练提交（总评 2%）**　提款判定表与超额反例。课堂产出 1 分，解释理由或修正过程 1 分。独立于课后作业评分。

[六周课程大纲](./Lean4-Six-Week-Syllabus.md) · [主教材《The Hitchhiker’s Guide to Logical Verification》2026 LMU 版](./hitchhikers_guide_2026_lmu_desktop.pdf)

> 账户余额为 2。取走 2 和取走 5，程序都返回 0。仅凭这个返回值，调用方应该发放现金吗？

本周从这个问题出发。学员将设计一个能区分成功与失败的接口，用 Lean 写出两条业务规则，完成至少一条对任意自然数输入成立的证明。最后再试着写一个能通过这两条性质、却根本无法提款的程序。

## 备课与学习安排

| 环节 | 时长 | 离开课堂前应有的成果 |
|---|---:|---|
| 直播一 · Opening | 90 分钟 | 一个能重现问题的输入，一条 Lean 接受的证明 |
| 直播二 · 从程序到命题 | 90 分钟 | 能读出函数类型、命题与证明，能解释目标窗口 |
| 在线实践 · 钱包接口评审 | 90 分钟 | 可执行的提款函数、三个检查、两条规格草稿 |
| 自学 | 3–4 小时 | 阅读 45–60 分钟，编码与证明 105–135 分钟，互评与修订 30–45 分钟 |

### 教材阅读地图

页码按书中印刷页码。教材用自然数、列表和算术表达式介绍 Lean。提款案例是本课设计的应用练习。

| 阅读位置 | 阅读任务 | 把问题带到课堂 |
|---|---|---|
| §§1.1–1.3，第 3–7 页 | 圈出类型、变量、函数应用和匿名函数 | 为什么传入一个参数后，结果还可以是函数？ |
| §2.1，第 11–15 页 | 对照自然数与列表的构造器 | 一个类型有哪些可能的值？ |
| §2.2，第 15–19 页 | 看函数定义、模式匹配、递归与隐式参数 | 计算时 Lean 如何选择分支？ |
| §2.3，第 19–20 页 | 分开读定理参数和冒号之后的命题 | 哪些量可以任意选择，哪些是已知条件？ |
| §§12.1–12.2，第 163–166 页 | 导读宇宙层级、命题量化和证明无关性 | 为什么 `∀ n : Nat, n = n` 仍然是命题？ |

本周不考宇宙层级推导、归纳证明或复杂策略。只用到少量第 3 章的策略，第二周再系统学习。

### 开课前检查

- **讲师**准备带有 `lean-toolchain` 的课程仓库、线上投票和分组讨论室。演示时并排显示编辑器和 Lean Infoview，先折叠文末参考解。给尚未装好环境的学员安排一位共享屏幕的搭档。
- **学员**安装 Lean 4 和 VS Code 的 Lean 4 扩展，在项目根目录打开 VS Code。已有课程项目时先运行 `lake build`。没有课程项目也可以在装有 Lean 4 的目录中新建 `Lecture01.lean`。本周代码只依赖 Lean 默认导入，不用 Mathlib。
- **运行约定**：标有“课堂代码”的片段按顺序放入同一个 `Lecture01.lean`。作业模板和参考解分别独立使用，不要把两份同名定义拼接。可在编辑器查看输出，或在文件所在目录执行 `lean Lecture01.lean`。在 Lake 项目里可用 `lake env lean Lecture01.lean`。
- **输入提示**：在 Lean 编辑器输入 `\to`、`\le`、`\forall`、`\fun` 后按空格，可分别得到 →、≤、∀、λ。匿名函数也可直接写 `fun x => ...`。

## 直播一｜Opening：余额为零，提款成功了吗？

### 00–15 分钟 · 开场、分组与结课目标

**讲师开场白**

> 今天假设你负责给钱包的提款按钮接一个函数。函数返回零，前端要显示“提款成功，余额为零”，还是“余额不足”？先别写代码。请在聊天框写下你希望函数额外告诉你的那条信息。

先让所有人独立提交答案，再邀请两人分别从调用方和实现方解释。把“剩余金额”和“操作是否成功”分两列记录。全班沿用同一个约定：金额用最小货币单位表示，零元提款允许，恰好取完算成功，超额必须拒绝。暂不考虑手续费、身份验证、并发和持久化。

用一张图介绍六周路线：定义规格 → 组织证明 → 验证算法 → 处理状态与异常 → 验证循环 → 展示项目。Demo Day 每组会现场改错一行程序，解释 Lean 能否发现错误。可个人完成或 2–3 人组队，本场先两人结对，一人写代码、一人负责找反例。

### 15–35 分钟 · 三种证据各能说明什么？

先投票：“1000 次提款测试全部通过，能否据此断言所有超额请求都失败？”请选“能”的学员说出需要额外满足的条件，例如输入域是否有限、测试是否已经穷举。

| 方法 | 本例中怎么做 | 结果能支持什么结论 |
|---|---|---|
| 单元测试 | 检查余额 10、提款 3 应剩 7 | 这个输入产生了预期结果 |
| 性质测试 | 生成多组余额和金额，检查成功时金额守恒，专门生成边界值 | 可自动寻找反例，结论受样本和检查条件限制 |
| 形式化证明 | 对任意余额、金额和成功结果证明守恒 | 在模型和假设范围内，所有满足条件的输入都满足命题 |

**追问**：如果检查条件只写成“输出余额非负”，一个总是返回 0 的程序会怎样？只要返回值类型是 `Nat`，非负就已得到保证。继续增加同一类测试也无法补全漏掉的需求。

### 35–60 分钟 · 现场演示：两个通过的检查与一个反例

**课堂代码 1**。先只运行前两个 `#eval`，请学员预测第三个结果，再展开最后一行。

```lean
def balanceOnly (balance amount : Nat) : Nat :=
  balance - amount

#eval balanceOnly 10 3  -- 7
#eval balanceOnly 2 2   -- 0
#eval balanceOnly 2 5   -- 0
#eval (2 : Int) - 5     -- -3
```

**讲解**：Lean 的自然数减法在 0 截断。改用整数能表示负数，但仍需业务规则决定是否拒绝请求。让学员说出一个无法仅凭余额回答的问题，例如“是否应该写入成功交易记录”。

**白板练习**：假设调用方拿到新余额 `r`，尝试用 `r + amount = balance` 判断这是不是一次正确的成功提款。代入上面三组数，第三组得到 `0 + 5 ≠ 2`。这反驳了“每次返回都能当作成功”的假设。先把成功与失败分开表示，再决定各自需要证明什么。

### 60–90 分钟 · 环境检查与第一个证明

前 10 分钟让每个人运行课堂代码 1，随后跟写下面的代码。最后 5 分钟进行同伴复述。

**课堂代码 2**

```lean
#check balanceOnly
#check balanceOnly 10
#check balanceOnly 10 3 = 7

example : balanceOnly 10 3 = 7 := by
  rfl

theorem withdrawZero (b : Nat) : balanceOnly b 0 = b := by
  rfl
```

1. 把光标移到 `rfl` 前，读出 `⊢` 右侧的目标。第一条没有变量，第二条的上下文有任意自然数 `b`。
2. `rfl` 在等式两边按定义化简后相同时收尾。这里自然数减零可直接化简。它不会自动证明任意算术等式。
3. 把第一条的 7 临时改成 8。观察失败后恢复。再问：“如果改的只是需求，为什么证明会跟着失败？”
4. `example` 检查一个匿名结论，`theorem` 把证明命名以便复用。是否覆盖一般情形取决于命题里的参数，与有没有名字无关。

**离场题**：用一句话解释为何 `withdrawZero` 适用于余额 100 万，却不能说明超额提款会被拒绝。

## 直播二｜从程序到命题

### 00–15 分钟 · 类型、项与函数应用（§§1.1–1.3）

板书 `t : T`，读作“项 t 的类型是 T”。数字、变量、函数和函数调用的结果都可以是项。类型检查回答一个表达式是否符合要求，类型推断则从已有信息补出省略的类型。

**课堂代码 3**

```lean
#check (7 : Nat)
#check Nat.succ
#check fun x : Nat => x + 1
#check (fun x => balanceOnly x 3)

def fromTen : Nat → Nat := balanceOnly 10
#eval fromTen 4
```

把 `Nat → Nat → Nat` 加上括号，得到 `Nat → (Nat → Nat)`。固定余额 10 后，还需要一个提款金额，所以 `fromTen` 是函数。末行结果为 6。让学员把固定余额改成固定提款额 3，答案可以是 `fun b => balanceOnly b 3`。

**易错点**：不要把 `balanceOnly 10` 读成取款 10。参数顺序写在定义中，类型相同的两个参数即使交换也可能通过检查。请用一个不对称的例子检查顺序。

### 15–35 分钟 · 数据类型决定能表达哪些结果（§2.1）

教材从 `Nat.zero` 和 `Nat.succ` 介绍构造器，再把同一思路推广到列表。这里用自定义类型演示两种返回路径，再看看 Lean 已有的 `Option`。

**课堂代码 4**

```lean
inductive Receipt where
  | paid (remaining : Nat)
  | rejected

#check Receipt.paid
#check Receipt.rejected
#check Option Nat
#check (some 0 : Option Nat)
#check (none : Option Nat)

def describe : Option Nat → String
  | none => "declined"
  | some 0 => "empty"
  | some (Nat.succ _) => "remaining"

#eval describe none       -- "declined"
#eval describe (some 0)   -- "empty"
#eval describe (some 7)   -- "remaining"
```

`Receipt.paid` 需要一个剩余金额，`Receipt.rejected` 不需要额外信息。同样，`some 0` 包含一个确定的零余额，`none` 表示这次没有成功结果。`none` 本身不说明失败原因。第四周需要区分错误时再引入 `Except`。

**现场操作**：临时删除最后一个模式，读 Lean 对缺漏分支的提示，再补回。问学员，删除 `some 0` 这一行后，其他两个分支能否处理零？不能，任何自然数的后继至少为 1。

### 35–50 分钟 · 递归、模式匹配与隐式参数（§2.2）

**课堂代码 5**。计算一批回执中成功的笔数。

```lean
def countPaid {α : Type} : List (Option α) → Nat
  | [] => 0
  | none :: rest => countPaid rest
  | some _ :: rest => Nat.succ (countPaid rest)

#check @countPaid
#eval countPaid [some 0, none, some 7]  -- 2
#eval countPaid [some "ok", none]       -- 1
#eval countPaid (α := Nat) []           -- 0
```

请学员在纸上展开第一组输入。第一项成功，第二项失败，第三项成功，尾部空列表返回 0，合计 2。每次只递归处理更短的尾部。这里的 `_` 表示不读取结果内容，因而零余额仍然计入成功。

`{α : Type}` 是隐式参数。带值的列表通常足以推断元素类型。只有空列表时，可以用 `(α := Nat)` 明确指定。让学员解释为什么同一个函数还能统计字符串回执。

### 50–70 分钟 · 从计算结果到定理（§2.3）

**课堂代码 6**

```lean
#eval balanceOnly 2 5
#check (balanceOnly 2 5 = 0)
#check (balanceOnly 2 5 = 9)
#eval decide (balanceOnly 2 5 = 9)
#check Nat.sub_add_cancel

theorem restore (b a : Nat) (h : a ≤ b) :
    balanceOnly b a + a = b := by
  exact Nat.sub_add_cancel h

#check restore
#check restore 10 3
```

让学员先看两个等式的类型。真假不同的命题都可以具有类型 `Prop`。`#check` 检查表达式是否有意义，不判断该命题是否成立。这里自然数相等可判定，所以 `decide` 能把具体判断转成布尔值，第四行得到 `false`。

**逐行读证明**

| 窗口信息 | 业务含义 |
|---|---|
| `b a : Nat` | 余额和提款额可以任意选择 |
| `h : a ≤ b` | 这次调用已知余额充足 |
| `⊢ balanceOnly b a + a = b` | 需要证明余额守恒 |
| `Nat.sub_add_cancel h` | 库定理把充足性证据变成减去再加回的等式证明 |
| `exact` | 用该证明完成目标，Lean 可按定义展开 `balanceOnly` |

**互动**：把 `h` 从参数中删去，先别修证明。请同伴给出反例并说明应该改定理还是改程序。余额 2、提款 5 就足以推翻无前提的等式。恢复参数，观察 `restore 10 3` 仍需要一份 `3 ≤ 10` 的证据。

### 70–83 分钟 · 命题、证明和宇宙（§§12.1–12.2）

**课堂代码 7**

```lean
#check Nat
#check Prop
#check Type
#check Type 1
#check (∀ n : Nat, n = n)
#check (∀ P : Prop, P → P)

theorem keepEvidence (P : Prop) (h : P) : P := h
example (P : Prop) (p q : P) : p = q := by
  rfl
```

- **层级**：`Nat : Type`，`Prop : Type`，`Type : Type 1`，`Type 1 : Type 2`。层级让类型本身也可以被分类，同时避免假设 `Type : Type`。
- **命题即类型**：如果 `P : Prop`，那么给出 `h : P` 就是提供 P 的证明。`keepEvidence` 直接交还已有证据，说明证明也能写成普通项。
- **非直谓性**：即使量化范围包含全部命题，只要结论是命题，`∀ P : Prop, P → P` 仍在 `Prop` 中。本周只需能识别这个现象。
- **证明无关性**：给定同一命题的两个证明，Lean 将它们视为定义相等。不同余额、不同交易回执依然可以是不同的数据。若需要记录审批人，应把身份存成数据字段。

### 83–90 分钟 · 闭卷小测

1. `balanceOnly 8` 的类型是什么？
2. `#check (2 = 5)` 能成功，是否说明 Lean 接受了错误证明？
3. `some 0` 与 `none` 分别允许前端显示什么？
4. `restore` 的证明中，哪一个参数排除了超额请求？

**讲师答案**：① `Nat → Nat`。② 只能推出表达式是命题。③ 成功且余额清零、拒绝提款。④ `h : a ≤ b`。

## 在线实践｜90 分钟钱包接口评审

每组两人。前半程由实现者共享屏幕，评审者只看接口和例子。中途交换角色。单人练习时先写预期结果，再写程序。

### 00–15 分钟 · 先填判定表

| 余额 b | 金额 a | 预期返回 | 需要覆盖的规则 |
|---:|---:|---|---|
| 10 | 3 | `some 7` | 正常成功 |
| 2 | 2 | `some 0` | 相等时成功 |
| 2 | 5 | `none` | 余额不足 |
| 8 | 0 | `some 8` | 允许零金额 |
| 0 | 0 | `some 0` | 两个边界重叠 |

先让每组用文字解释第三行。返回 `none` 表明函数报告失败。当前函数没有数据库、外部账户或交易记录，因此这一行不能证明真实系统已回滚。

### 15–35 分钟 · 写代码并重现边界错误

**课堂代码 8**。请先找出哪两行会违反判定表，再运行。

```lean
def strictWithdraw (b a : Nat) : Option Nat :=
  if a < b then some (b - a) else none

#eval strictWithdraw 10 3
#eval strictWithdraw 2 2
#eval strictWithdraw 2 5
#eval strictWithdraw 8 0
#eval strictWithdraw 0 0
```

第 2、5 行输入都会触发错误。把严格小于改成小于等于，在自己的作业文件里命名为 `withdraw`。用 `example` 写出检查而非只读输出，这样未来的错误会令编译检查失败。

### 35–55 分钟 · 把自然语言翻译成命题

先遮住右栏。请评审者只看左栏，提出需要引入哪些变量、成功结果从何而来。

| 需求 | Lean 命题，假设 b、a、r 都是自然数 |
|---|---|
| 余额不足一定失败 | `b < a → withdraw b a = none` |
| 只要成功，余额就守恒 | `withdraw b a = some r → r + a = b` |
| 余额充足一定按规定成功 | `a ≤ b → withdraw b a = some (b - a)` |

第二行的 `r` 必须绑定到实际返回值。若省略成功假设，任意给一个错误的 `r` 就能推翻等式。第三行是加强规格，用来约束哪些请求必须成功。

### 55–75 分钟 · 在目标窗口里排查证明

带练先做第一行。把 `b < a` 作为参数 `h`，此时目标是 `withdraw b a = none`。第一步得到 `¬ a ≤ b`，第二步将它用于条件表达式。让学员先说出下一行希望看到什么目标，再运行策略。

| 卡住的位置 | 先检查 | 只给一步的提示 |
|---|---|---|
| 无法确定 `none` 的元素类型 | 是否单独执行了 `#check none` | 写 `#check (none : Option Nat)` |
| 目标仍显示 `withdraw b a` | 是否展开了自定义函数 | 试 `unfold withdraw` |
| 展开后仍有 `if` | 条件需要 `a ≤ b` 还是其否定 | 试 `have hn : ¬ a ≤ b := Nat.not_le_of_gt h` |
| 成功性质里出现任意 `r` | 是否使用了成功返回的等式 | 先按 `a ≤ b` 分情况，再化简成功假设 |

### 75–90 分钟 · 用坏实现审查好规格

**课堂代码 9**

```lean
def alwaysReject (_b _a : Nat) : Option Nat := none

example (b a : Nat) (_h : b < a) : alwaysReject b a = none := by
  rfl

example (b a r : Nat) (h : alwaysReject b a = some r) :
    r + a = b := by
  simp [alwaysReject] at h
```

这个函数满足前两条一般性质。第一条很容易理解。第二条的前提永远不成立，因此没有成功结果能成为反例，这叫作**空真**。请各组用一个具体输入和一条一般规格分别排除这个实现。输入可选 `10, 3`，一般规格可用上表第三行。

**收尾讨论**：三个样例能够排除 `alwaysReject`，而两条一般性命题没有排除它。反过来，只在金额等于 99 时犯错的程序可能通过三个样例。测试与证明都需要选择恰当的检查条件。

## 实践作业｜Week01.lean

### 任务与提交要求

提交一个 `Week01.lean`，文件开头用注释说明参数顺序、零金额规则和失败含义。下面是独立模板。先用 `#eval` 观察，再把三个预期结果写成 Lean 能检查的等式。模板中的 `none` 是故意保留的错误实现。

```lean
-- Week01.lean
-- TODO: 用三句话写明接口约定。
def withdraw (b a : Nat) : Option Nat :=
  none  -- TODO: 替换为你的实现

#eval withdraw 10 3
#eval withdraw 2 2
#eval withdraw 2 5

-- TODO: 补齐三条 example。第一条的写法如下。
-- example : withdraw 10 3 = some 7 := by rfl

theorem overdraftFails (b a : Nat) (h : b < a) :
    withdraw b a = none := by
  sorry

theorem successConserves (b a r : Nat)
    (h : withdraw b a = some r) :
    r + a = b := by
  sorry

-- TODO: 用一句话解释三个例子为什么不能替代一般性证明。
-- TODO: 哪一种错误实现可以满足上面两条一般性质？怎样加强规格？
```

**最低提交标准**

1. 实现接口并通过余额充足、恰好取完、余额不足三条具体等式检查。不得只贴运行结果。
2. 保留两条一般性命题的含义，至少完成一条证明。若另一条暂未完成，把它的完整声明移入注释，并标注“待证”和当前困难。交付文件的活动代码中不得保留 `sorry`、`admit` 或新增公理。
3. 回答模板末尾两问。另附一个自行设计的边界例子，说明它能发现哪种错误。
4. 运行 `lean Week01.lean`，或在项目里运行 `lake env lean Week01.lean`。确认没有错误，检查是否有占位证明警告。单独运行 `lake build` 时要确认作业文件实际被构建目标导入。

**进阶挑战**：完成两条证明，再补上余额充足时一定成功的定理。把 `≤` 临时改为 `<`，记录哪些定理仍成立、哪条检查先暴露了问题。提交前恢复正确实现。

### 本周评分（满分 10 分，折合课程总评 6%）

| 分值 | 检查内容 |
|---:|---|
| 2 | 接口与实现符合约定，能区分成功清零和失败 |
| 2 | 三条可检查的等式与一个自选边界例子 |
| 2 | 两条命题准确量化输入与返回值，前提没有偷换需求 |
| 3 | 至少一个一般性证明完整通过，能够解释使用的假设 |
| 1 | 解释样例的局限，指出弱规格并提出加强办法 |

### 助教互评清单

- [ ] 交换余额和金额后，是否有检查能发现参数写反？
- [ ] 等额提款是否返回 `some 0`？零元提款是否符合约定？
- [ ] 成功定理中的余额来自函数的实际返回值吗？
- [ ] 若把函数改成永远失败，哪项检查会阻止提交？
- [ ] 文件能独立检查吗？已证和待证的性质是否区分清楚？

## 讲师附录｜参考解与讲评

<details>
<summary>完成独立练习后展开。此代码块可单独保存为 Week01Solution.lean。</summary>

```lean
-- 第一个参数是余额，第二个是提款金额。
-- 零金额允许。none 表示请求被拒绝，不描述外部状态。
def withdraw (b a : Nat) : Option Nat :=
  if a ≤ b then some (b - a) else none

example : withdraw 10 3 = some 7 := by rfl
example : withdraw 2 2 = some 0 := by rfl
example : withdraw 2 5 = none := by rfl
example : withdraw 0 0 = some 0 := by rfl
example : withdraw 8 0 = some 8 := by rfl

theorem overdraftFails (b a : Nat) (h : b < a) :
    withdraw b a = none := by
  have hn : ¬ a ≤ b := Nat.not_le_of_gt h
  simp [withdraw, hn]

theorem successConserves (b a r : Nat)
    (h : withdraw b a = some r) :
    r + a = b := by
  by_cases ha : a ≤ b
  · have heq : b - a = r := by
      simpa [withdraw, ha] using h
    rw [← heq]
    exact Nat.sub_add_cancel ha
  · simp [withdraw, ha] at h

theorem enoughSucceeds (b a : Nat) (ha : a ≤ b) :
    withdraw b a = some (b - a) := by
  simp [withdraw, ha]

-- 三组输入没有覆盖所有自然数，例如程序可能只在提款额为 99 时出错。
-- 永远拒绝可满足前两条性质，enoughSucceeds 排除了它。
-- 0, 0 能发现误拒绝空账户上零元请求的实现。
```

**讲评顺序**

1. 在 `overdraftFails` 中，先把业务前提 `b < a` 变成分支能直接使用的 `¬ a ≤ b`。展开定义，就只剩失败分支。
2. 在 `successConserves` 中，`by_cases` 产生两个子目标。余额充足时，成功假设化简为 `some (b - a) = some r`。构造器的单射性给出 `b - a = r`。从右向左重写后，使用课堂中的减法引理。
3. 余额不足时，假设变成 `none = some r`。两个构造器不能相等，所以该分支不存在，这就是 `simp ... at h` 能结束证明的原因。
4. 把 `≤` 改成 `<`，前两条性质仍成立，等额提款的具体例子和 `enoughSucceeds` 失败。让学员解释：“只要成功就正确”与“应该成功时必须成功”分别排除哪类错误？

</details>

### 概念自测（不计分）

比较 `#check Nat`、`#check 2`、`#check (2 = 3)`、`#check (∀ n : Nat, n = n)`。依次得到 Type、Nat、Prop、Prop。后两个结果能否说明真假？说明判断一个命题与证明一个命题需要哪些不同的证据。

### 下周衔接

下周会系统练习目标拆解、等式重写和子类型。课前想一想：若内部函数只接受一份已经确认 `a ≤ b` 的请求，谁应当检查外部输入？谁负责把检查结果交给内部函数？

---

**代码核验说明**：讲义中的 Lean 片段按课堂顺序、作业模板、独立参考解分组。模板刻意包含未完成证明。编写时本机没有可用的 Lean 4 工具链，临时下载超时，未完成编译验证。
