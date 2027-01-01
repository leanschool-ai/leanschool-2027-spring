# 第二周｜交互式证明与类型约束：谁来保证账户余额不超限？

[课堂代码](./Examples/Week02.lean) · [作业模板](./Assignments/Week02.lean) · [讲师参考解](./Solutions/Week02.lean)

**带练提交（总评 2%）**　存款接口的错误注入记录。课堂产出 1 分，解释理由或修正过程 1 分。独立于课后作业评分。

[六周课程大纲](./Lean4-Six-Week-Syllabus.md) · [第一周讲义](./Lean4-Week01-Opening-and-Specifications.md) · [主教材《The Hitchhiker’s Guide to Logical Verification》](./hitchhikers_guide_2026_lmu_desktop.pdf)

> 账户余额为 8，上限为 10。收到一笔 3 的存款，程序把余额改为 11，同时把上限改为 11。新账户仍满足“余额不超过上限”。这次更新正确吗？

本周用这笔存款区分两个容易混淆的问题：**一个状态是否合法？从旧状态到新状态的这次变化是否符合业务规则？** 第一问可以交给类型系统，第二问需要把新旧状态放进同一条定理。

## 备课与学习安排

| 环节 | 时长 | 可检查的学习成果 |
|---|---:|---|
| 直播一 · 从目标倒推 | 90 分钟 | 读懂上下文与目标，手写逻辑证明并排查一次重写失败 |
| 直播二 · 组织证明与设计接口 | 90 分钟 | 用归纳法证明递归函数性质，比较三种接口的证明责任 |
| 在线带练 · 存款接口评审 | 90 分钟 | 实现可拒绝的更新，证明它与旧账户的关系 |
| 自学 | 3–4 小时 | 阅读 45–60 分钟，作业 105–135 分钟，组队与互评 30–45 分钟 |

### 教材阅读地图

页码按 2026 LMU 版印刷页码。课堂沿用教材的证明方法和 §4.6 的有界选择问题，存款接口为本课改编。

| 教材位置 | 阅读重点 | 课前尝试 |
|---|---|---|
| §§3.1–3.3，第 24–30 页 | 策略模式、联结词、量词 | 写下证明 P → Q 时可以暂时假设什么 |
| §§3.4–3.5，第 31–32 页 | 等式与重写 | 把同一条等式分别从左向右、从右向左读一遍 |
| §§3.6–3.8，第 33–35 页 | 数学归纳法、归纳策略与收尾 | 找出基本情形、归纳假设和归纳目标 |
| §§4.1–4.5，第 37–47 页 | 结构化证明、局部结论、计算链 | 圈出每一步所依赖的假设 |
| §4.6，第 48–49 页；§12.4，第 168–170 页 | 依赖类型、子类型 | 解释为什么一个值可以同时携带合法性证据 |
| §§5.1–5.4，第 57–61 页 | 带练参考，归纳类型、结构递归、模式匹配 | 找出递归调用中变小的参数 |
| §4.7，第 50–51 页 | 选读，命题即类型 | 用第一周的证明项解释 `exact h` |

**讲师准备** — 将编辑器与 Infoview 并排，预先准备两份账户更新结果供投票。第一次演示时折叠证明正文，先让学员预测目标如何变化。课前复习第一周的 `Option Nat`、`some`、`none` 和 `rfl`。

**文件约定** — 课堂代码 1–9 依次复制到同一个 `Lecture02.lean`。作业模板与参考解各自独立，均使用 Lean 4 默认导入，无需 Mathlib。运行 `lean Lecture02.lean`，或在课程仓库执行 `lake env lean Lecture02.lean`。在输入法为英文时用 `\and`、`\or`、`\exists`、`\langle`、`\rangle`、`\leftarrow` 输入 ∧、∨、∃、⟨、⟩、←。

## 直播一｜从目标倒推

### 00–10 分钟 · 复盘与投票

**讲师开场**

> 上周我们发现，一个永远拒绝的程序可以证明“只要提款成功，余额就守恒”。今天我们把方向反过来，给账户存钱。既然 Lean 能要求每个账户都合法，是不是只要程序能构造出新账户，存款就一定正确？

投屏显示以下候选结果。旧账户一律为余额 8、上限 10。要求每个人分别投两票：新状态是否合法？更新是否符合存款要求？

| 存入 | 返回 | 新状态是否合法 | 业务判断 |
|---:|---|---|---|
| 2 | 成功，余额 10，上限 10 | 是 | 正确，恰好到上限 |
| 3 | 成功，余额 11，上限 11 | 是 | 错误，擅自提高上限 |
| 1 | 成功，余额 8，上限 10 | 是 | 错误，没有入账 |
| 1 | 拒绝 | 无新状态 | 错误，有足够空间 |

把最后一列先遮住。讨论后约定：金额使用自然数，允许存入 0，等于上限时成功，不允许部分入账，存款不得改变上限。

### 10–25 分钟 · 读懂证明状态（§§3.1–3.2）

**课堂代码 1**。先写到 `by`，再逐行补齐。P 可以理解为“存款已获批准”，Q 表示“可以生成回执”。

```lean
theorem issueReceipt (P Q : Prop) (rule : P → Q) : P → Q := by
  intro approved
  apply rule
  exact approved

theorem issueReceiptDirect (P Q : Prop) (rule : P → Q) : P → Q :=
  fun approved => rule approved
```

| 光标位置 | 新增信息 | 当前目标 | 下一步为什么可行 |
|---|---|---|---|
| `by` 后 | 已有 `rule : P → Q` | `⊢ P → Q` | 先假设前件成立 |
| `intro approved` 后 | `approved : P` | `⊢ Q` | 找结论为 Q 的规则 |
| `apply rule` 后 | 上下文不变 | `⊢ P` | 规则把任务缩小到它的前提 |
| `exact approved` 后 | 无 | 无剩余目标 | 已提供所需证据 |

**即时练习**：把最后两行合并为 `exact rule approved`。再试着在 `intro` 后直接写 `exact rule`，让学员指出此时 Lean 需要 Q，而手里拿的是 P → Q。恢复可运行代码。

### 25–45 分钟 · 合取、析取与量词（§3.3）

**课堂代码 2**。同一句话在目标中和在假设中，处理方式不同。

```lean
example (P Q : Prop) : P ∧ Q → Q ∧ P := by
  intro h
  constructor
  · exact h.2
  · exact h.1

example (P Q : Prop) : P ∨ Q → Q ∨ P := by
  intro h
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq

example : ∀ b : Nat, ∃ r : Nat, r + 0 = b := by
  intro b
  exact ⟨b, rfl⟩
```

- **合取**：要证明两个条件同时成立，`constructor` 产生两个目标。已知合取时，用 `h.1` 和 `h.2` 取出证据。
- **析取**：已知两个分支至少有一个成立，`cases` 让我们在两种情形下分别证明目标。目标为析取时，选择能证明的一边即可。
- **量词**：全称目标用 `intro` 引入任意对象。存在目标要给出见证和证明。这里见证取当前余额 b，因此可以依赖刚引入的 b。

**两人讨论**：把最后一题的量词顺序交换成 `∃ r : Nat, ∀ b : Nat, r + 0 = b`。要求学员用 b = 0 与 b = 1 解释为什么找不到同一个 r。把这个结论带回钱包：新余额必须能依赖旧余额和存款额。

### 45–65 分钟 · 等式的方向（§§3.4–3.5）

**课堂代码 3**。假设 r 是更新后的余额。让学员先在纸上用箭头标注准备替换的子表达式。

```lean
example (b a r limit : Nat)
    (recorded : r = b + a) (fits : b + a ≤ limit) : r ≤ limit := by
  rw [recorded]
  exact fits

example (b a r limit : Nat)
    (recorded : r = b + a) (fits : b + a ≤ limit) : r ≤ limit := by
  rw [← recorded] at fits
  exact fits

example (b a r : Nat) (h : some (b + a) = some r) : r = b + a := by
  have e : b + a = r := by simpa using h
  exact e.symm
```

**现场排错**：在第一题把 `rw [recorded]` 改为 `rw [← recorded]`。目标只有 r，没有 `b + a`，因此找不到要替换的位置。第二题把同一方向用在假设上，正好能找到它。

第三题回到第一周。相同构造器包住的两个值相等，便可推出内部值相等。`simpa using h` 会化简目标和提供的证据，并检查它们能否匹配。最后显式使用等式对称性。让学员指出哪一步取出了金额，哪一步改变了方向。

### 65–83 分钟 · 从递归定义读出归纳证明（§§3.6–3.8）

**课堂代码 4**。把 n 次“每次存入 1”作为数学模型，暂不添加上限。先问：程序按哪个参数分支？递归调用保留了哪些参数？

```lean
def creditUnits (b : Nat) : Nat → Nat
  | 0 => b
  | Nat.succ n => Nat.succ (creditUnits b n)

#eval creditUnits 8 2

theorem creditUnits_eq (b n : Nat) : creditUnits b n = b + n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    change Nat.succ (creditUnits b k) = Nat.succ (b + k)
    rw [ih]
```

1. **基本情形**：零次入账，左边按定义得到 b，右边 `b + 0` 也化简为 b。
2. **归纳假设**：`ih : creditUnits b k = b + k`。只允许使用比当前次数少一次的结果。
3. **归纳步骤**：`change` 把按定义相等的目标改写成便于观察的形状。两边最外层都是 `Nat.succ`。用 `ih` 重写内部表达式即可。
4. **范围检查**：即使定理成立，运行 `creditUnits 8 3` 仍会得到 11。这个函数没有接收上限。请学员说明为什么不能把这条证明当作账户安全证明。

### 83–90 分钟 · 离场题

1. 有 `h : P ∧ Q`，目标是 Q，最短可以写什么？
2. 有 `e : old + amount = new`，要在目标中把 new 换成左边，箭头朝哪边？
3. 对 `creditUnits` 按 b 归纳，为什么不如按 n 自然？

**答案**：① `exact h.2`。② `rw [← e]`。③ 递归调用减小的是 n，按 n 归纳得到的假设正好覆盖递归调用。

## 直播二｜组织证明与设计接口

### 00–20 分钟 · 从已有证据向前推（§§4.1–4.5）

**课堂代码 5**。除了账户上限，系统另有一个全局上限。希望从两个局部约束推出新余额不超过全局上限。

```lean
theorem withinGlobal (b a r cap globalCap : Nat)
    (posted : r = b + a) (fits : b + a ≤ cap)
    (policy : cap ≤ globalCap) : r ≤ globalCap := by
  have localBound : r ≤ cap := by
    rw [posted]
    exact fits
  exact Nat.le_trans localBound policy

example (b a r cap globalCap : Nat)
    (posted : r = b + a) (fits : b + a ≤ cap)
    (policy : cap ≤ globalCap) : r ≤ globalCap := by
  calc
    r = b + a := posted
    _ ≤ cap := fits
    _ ≤ globalCap := policy
```

先让学员给中间结论取一个反映用途的名字。第一版用 `have` 保存可复用的事实，第二版用 `calc` 保留一条便于审查的计算链。每个 `_` 承接上一行右侧。遮住 `policy`，请学员指出哪一步失去依据，并构造局部上限高于全局上限的例子。

### 20–40 分钟 · 一个返回值怎样携带证明（§4.6、§12.4）

教材 §4.6 提出一个选择问题：给定 n，返回不大于 n 的自然数。先请学员选一个总能满足要求的值。0 和 n 都可以。它们说明规格并未要求随机、最优或唯一。

**课堂代码 6**

```lean
def pickZero (n : Nat) : {i : Nat // i ≤ n} :=
  ⟨0, Nat.zero_le n⟩

def pickMax (n : Nat) : {i : Nat // i ≤ n} :=
  ⟨n, Nat.le_refl n⟩

#eval (pickZero 10).val
#eval (pickMax 10).val
#check (pickMax 10).property

example (n : Nat) : (pickMax n).val ≤ n :=
  (pickMax n).property
```

- `{i : Nat // i ≤ n}` 是一个子类型。参数 n 出现在返回类型里，因而 `pickMax` 的结果类型依赖输入。
- `⟨值, 证明⟩` 打包数据与证据。用 `.val` 取数据，`.property` 取证明。若目标是证明该值合规，无需再次检查。
- **互动**：类型为“至多 10”的结果要放到“至多 20”的位置时，还需要什么？要把原有上界与 `10 ≤ 20` 合起来，再构造目标类型。Lean 不会仅凭两个类型看起来相似就自动放宽限制。

### 40–65 分钟 · 比较三种接口（§4.6、§12.4）

**课堂代码 7**。把上限固定成类型参数，先只考虑如何构造一个合法余额。

```lean
abbrev Balance (cap : Nat) := {b : Nat // b ≤ cap}

def acceptKnown (cap b : Nat) (h : b ≤ cap) : Balance cap :=
  ⟨b, h⟩

def readBalance (cap : Nat) (b : Balance cap) : Nat :=
  b.val

def checkBalance (cap b : Nat) : Option (Balance cap) :=
  if h : b ≤ cap then some ⟨b, h⟩ else none

#eval readBalance 10 (acceptKnown 10 8 (by decide))
#eval (checkBalance 10 11).map (fun x => x.val)
```

| 接口 | 调用者提供什么 | 证明从哪里来 | 适用场景 |
|---|---|---|---|
| `acceptKnown` | 数值和满足上限的证明 | 调用者已经有证据 | 内部计算已有上界引理 |
| `readBalance` | 已验证的余额 | 从子类型中读取 | 多个内部模块共享同一约束 |
| `checkBalance` | 未检查的数值 | 条件分支产生证据 | 表单、文件或外部请求 |

**逐行讲解**：`if h : b ≤ cap then ... else ...` 在成功分支中提供 `h : b ≤ cap`，正好能填到构造器第二个位置。在失败分支中，h 表示条件的否定。真正决定走哪个分支的是可判定的数值比较。

**改写练习**：把 `checkBalance` 的成功分支改成 `some ⟨0, Nat.zero_le cap⟩`。类型仍然正确，但输入 8 会被改写成 0。请写出一条能发现问题的性质：若检查成功并返回 x，则 `x.val = b`。

### 65–82 分钟 · 账户的内部不变量（§§5.1–5.4、§12.4）

**课堂代码 8**。这里用结构体把余额、上限和证明放在同一个对象中。结构体记法可补读 §5.5。

```lean
structure Account where
  balance : Nat
  limit : Nat
  valid : balance ≤ limit

def startAccount : Account := ⟨8, 10, by decide⟩

def raiseSilently (x : Account) (a : Nat) : Account :=
  ⟨x.balance + a, x.limit + a, Nat.add_le_add_right x.valid a⟩

example (x : Account) (a : Nat) :
    (raiseSilently x a).balance ≤ (raiseSilently x a).limit :=
  (raiseSilently x a).valid

#eval (raiseSilently startAccount 3).balance
#eval (raiseSilently startAccount 3).limit
```

回到开场。这个实现把余额和上限都增加 3，得到余额 11、上限 13。它与开场中的 11、11 一样满足新账户内部约束，却违反“存款不得改变上限”。请在白板上同时写下三条性质。

| 性质 | 能发现的问题 |
|---|---|
| `y.balance ≤ y.limit` | 新账户内部数据矛盾。构造 `Account` 时已保证 |
| `y.limit = x.limit` | 更新偷偷修改了政策上限 |
| `y.balance = x.balance + a` | 少入账、多入账或根本没入账 |

**关键推论**：从第一条与第二条才能推出 `y.balance ≤ x.limit`。只读取 `y.valid` 无法解释 y 与 x 的关系。

### 82–90 分钟 · 当堂设计评审

分组给出选择理由：若整个应用的上限都固定，`Balance cap` 适合在多个函数间传递。如果每个账户都有自己的上限，可用 `Account`，并在更新定理中写明上限是否变化。两种设计都要说明如何处理不可信的原始输入。

**离场题**：写出一个类型正确却违反业务规则的更新，并请另一位学员指出用哪一条关系性质可以排除它。若选择“永远拒绝”，还需要“满足条件时必须成功”的性质。

## 在线带练｜90 分钟存款接口评审

### 00–15 分钟 · 先写检查表

两人结对，第一人按业务规则填表，第二人分别扮演正常用户和试图更改上限的实现者。测试账户为余额 8、上限 10。

| 金额 | 预期结果 | 主要检查点 |
|---:|---|---|
| 0 | 成功，余额 8，上限 10 | 零金额不改变余额 |
| 1 | 成功，余额 9，上限 10 | 不能漏记 |
| 2 | 成功，余额 10，上限 10 | 等号属于成功分支 |
| 3 | 拒绝 | 不能擅自提高上限 |

### 15–35 分钟 · 先给调用者一份可用的收据

**课堂代码 9**。继续使用代码 8 的 `Account`。讲师先展示函数签名和检查，再逐步公开实现与证明。

```lean
def deposit (x : Account) (a : Nat) : Option Account :=
  if h : x.balance + a ≤ x.limit then
    some ⟨x.balance + a, x.limit, h⟩
  else
    none

def receipt (out : Option Account) : Option (Nat × Nat) :=
  out.map (fun y => (y.balance, y.limit))

#eval receipt (deposit startAccount 0)
#eval receipt (deposit startAccount 1)
example : receipt (deposit startAccount 2) = some (10, 10) := by rfl
example : receipt (deposit startAccount 3) = none := by rfl

theorem depositSpec (x y : Account) (a : Nat)
    (ok : deposit x a = some y) :
    y.balance = x.balance + a ∧ y.limit = x.limit := by
  unfold deposit at ok
  split at ok
  · have eq := Option.some.inj ok
    subst y
    exact ⟨rfl, rfl⟩
  · cases ok

theorem respectsOldLimit (x y : Account) (a : Nat)
    (ok : deposit x a = some y) : y.balance ≤ x.limit := by
  have sameLimit := (depositSpec x y a ok).2
  calc
    y.balance ≤ y.limit := y.valid
    _ = x.limit := sameLimit
```

`receipt` 只投影出要检查的两个数据字段，便于打印和比较。它保留了 `none`，不会把失败误显示成某个余额。比较第一周的 `Option Nat`，说明为什么这次仅看新余额可能漏掉上限被改的错误。

### 35–60 分钟 · 把证明拆成四次提问

| 停顿位置 | 请学员回答 | 讲师提示 |
|---|---|---|
| `unfold deposit at ok` 后 | 为什么展开假设？ | 目标只含字段，调用信息藏在 ok 中 |
| `split at ok` 后 | 哪个分支根本不可能？ | 拒绝分支要求 `none = some y` |
| `Option.some.inj ok` 后 | 为什么能消掉外层 some？ | 构造器的单射性给出两个账户相等 |
| `subst y` 后 | 为什么两个等式都能用 `rfl`？ | y 已被具体构造出的账户替换，投影按定义化简 |

交换角色。请第二位学员不展开 `deposit`，只借助 `depositSpec` 和 `y.valid` 完成 `respectsOldLimit`。这一步演示怎样让下游证明只依赖公共规格。

### 60–80 分钟 · 错误注入

每组只改一处，先预测哪些检查会失效。记录第一条暴露问题的检查，随后恢复原实现。证明脚本因代码结构变化而失效时，仍需用反例判断命题是否真的为假。

| 改动 | 仍可能成立 | 能排除错误的检查 |
|---|---|---|
| 把条件收紧为严格小于，并用 `Nat.le_of_lt h` 构造字段 | 每次成功都正确 | 恰好到上限的例子 |
| 成功分支改为 `some x` | 旧上限不变 | 金额为 1 时余额应为 9 |
| 无条件返回 `some (raiseSilently x a)` | 每个输出账户内部合法 | 上限不变、超限拒绝 |
| 无条件返回 `none` | 两条以成功为前提的定理都可为空真 | 合法金额一定成功 |

### 80–90 分钟 · 复盘与交接

请每组补完句子：“我们在函数入口检查了____，在成功分支里凭____构造账户，用____把新旧账户关联起来。”参考答案依次是新余额是否符合旧上限、分支证据 h、`depositSpec`。

最后追问：如果只拿到 `none`，能否断言数据库没有写入？本例是纯函数，模型里没有外部存储。第四周将用显式状态讨论失败后的可观察结果。

## 实践作业｜Week02.lean

### 任务 A · 六道证明题

独立完成逻辑、重写和归纳各两题。第一遍尽量沿用课堂策略，把最难的一步写成注释。归纳题请明确写出基本情形和归纳步骤。可先写出目标的纸笔推导。

| 题号 | 训练目标 | 卡住时的第一条提示 |
|---|---|---|
| L1 | 从合取中取出证据，构造新合取 | `h.1` 是一条规则 |
| L2 | 分析析取的两个来源 | 为两个分支分别构造 R |
| R1 | 用交易记录还原更新前余额 | 先换掉 r，再用 Nat.add_sub_cancel |
| R2 | 串联两次入账 | 展开两次记录后使用加法结合律 |
| I1 | 证明重复操作不改变起点差值 | 对第二个参数 n 归纳 |
| I2 | 证明分两批执行等同一次执行 | 选择会让 `m + n` 和最外层递归同时化简的参数 |

### 任务 B · 有界计数器 API

计数器有当前值和不可由本次操作修改的上限。每次请求增加 1，恰好达到上限允许，已经到达上限则拒绝。使用课堂账户方法完成下面的独立模板。也可以选择账户存款题，需保留可变金额参数、等额到账与超限拒绝检查，并自行写出旧上限与实际入账额的证明。

```lean
-- Week02.lean
theorem L1 (P Q : Prop) (h : (P → Q) ∧ P) : Q ∧ P := by
  sorry

theorem L2 (P Q R : Prop) (hp : P → R) (hq : Q → R) :
    P ∨ Q → R := by
  sorry

theorem R1 (b a r : Nat) (posted : r = b + a) : r - a = b := by
  sorry

theorem R2 (b a c r s : Nat) (first : r = b + a)
    (second : s = r + c) : s = b + (a + c) := by
  sorry

def tick (b : Nat) : Nat → Nat
  | 0 => b
  | Nat.succ n => Nat.succ (tick b n)

theorem I1 (b n : Nat) : tick (b + 1) n = tick b n + 1 := by
  sorry

theorem I2 (b m n : Nat) : tick b (m + n) = tick (tick b m) n := by
  sorry

structure Counter where
  value : Nat
  cap : Nat
  valid : value ≤ cap

def step (x : Counter) : Option Counter := by
  sorry

theorem stepSpec (x y : Counter) (ok : step x = some y) :
    y.value = x.value + 1 ∧ y.cap = x.cap := by
  sorry

theorem stepBound (x y : Counter) (ok : step x = some y) :
    y.value ≤ x.cap := by
  sorry

-- TODO: 用 example 检查 9/10 增至 10/10，以及 10/10 被拒绝。
-- TODO: 说明谁负责检查外部输入、谁构造证据、谁能复用它。
```

**进阶题**：证明只要 `x.value < x.cap`，就存在 y 使 `step x = some y`。再证明已满时必须拒绝。指出这两条一般命题如何加强只关注成功结果的规格。

### 选做｜直接操作子类型

定义 `BoundedNat (limit : Nat) := {n : Nat // n ≤ limit}`，实现 `mkBounded (limit n : Nat) : Option (BoundedNat limit)`。证明成功时结果的 .val 等于 n。提示：参照 checkBalance，用分支证据构造子类型，再从 some 的单射性取出等式。把成功分支改为总返回 0，观察何处失效。

### 提交与项目进度

1. 提交独立文件 `Week02.lean`，包含六题、一个更新接口、两条一般性定理、边界与拒绝两项检查，以及证明责任说明。移除所有 `sorry`、`admit` 和绕过证明的公理。不要提交仅靠 `#eval` 观察得到的截图。
2. 运行 `lean Week02.lean` 或 `lake env lean Week02.lean`。互评时请同伴试着用“永远拒绝”和“随意提高上限”攻击规格，并记录哪项检查能识别它们。
3. 本周完成结课项目组队或确认独立完成。候选题包括钱包、Mini Cedar、排序、表达式编译器和简化消息处理器。用三句话说明使用者、希望排除的错误和一个具体反例。下周提交正式提案和两条 Lean 定理声明。

**项目意向示例**：“财务管理员设置账户额度。我们希望排除普通存款擅自提高额度的情况。余额 8、上限 10 时，存入 3 却返回余额 11、上限 13 就是反例。”

### 评分（满分 10 分，折合总评 6%）

| 分值 | 评分依据 |
|---:|---|
| 3 | 六道小题各 0.5 分，归纳题能指出归纳假设的用处 |
| 2 | 更新接口处理到达上限和超限分支，成功时构造合法对象 |
| 2 | 证明实际更新量与上限不变，再推出相对于旧上限的界 |
| 1 | 一条边界成功、一条拒绝更新的可检查例子 |
| 1 | 准确说明运行时检查、证据构造和后续复用各由谁完成 |
| 1 | 项目意向与具体反例，说明现有规格能否排除它 |


## 讲师附录｜作业参考解

<details>
<summary>六道证明题与计数器参考实现，独立练习后展开</summary>

下面整段单独保存为 `Week02Solution.lean`。其中最后两个定理为进阶题。

```lean
theorem L1 (P Q : Prop) (h : (P → Q) ∧ P) : Q ∧ P := by
  constructor
  · exact h.1 h.2
  · exact h.2

theorem L2 (P Q R : Prop) (hp : P → R) (hq : Q → R) :
    P ∨ Q → R := by
  intro h
  cases h with
  | inl p => exact hp p
  | inr q => exact hq q

theorem R1 (b a r : Nat) (posted : r = b + a) : r - a = b := by
  rw [posted, Nat.add_sub_cancel]

theorem R2 (b a c r s : Nat) (first : r = b + a)
    (second : s = r + c) : s = b + (a + c) := by
  calc
    s = r + c := second
    _ = (b + a) + c := by rw [first]
    _ = b + (a + c) := Nat.add_assoc b a c

def tick (b : Nat) : Nat → Nat
  | 0 => b
  | Nat.succ n => Nat.succ (tick b n)

theorem I1 (b n : Nat) : tick (b + 1) n = tick b n + 1 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    change Nat.succ (tick (b + 1) k) = Nat.succ (tick b k + 1)
    rw [ih]

theorem I2 (b m n : Nat) : tick b (m + n) = tick (tick b m) n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    change Nat.succ (tick b (m + k)) = Nat.succ (tick (tick b m) k)
    rw [ih]

structure Counter where
  value : Nat
  cap : Nat
  valid : value ≤ cap

def step (x : Counter) : Option Counter :=
  if h : x.value + 1 ≤ x.cap then
    some ⟨x.value + 1, x.cap, h⟩
  else
    none

theorem stepSpec (x y : Counter) (ok : step x = some y) :
    y.value = x.value + 1 ∧ y.cap = x.cap := by
  unfold step at ok
  split at ok
  · have eq := Option.some.inj ok
    subst y
    exact ⟨rfl, rfl⟩
  · cases ok

theorem stepBound (x y : Counter) (ok : step x = some y) :
    y.value ≤ x.cap := by
  calc
    y.value ≤ y.cap := y.valid
    _ = x.cap := (stepSpec x y ok).2

def almostFull : Counter := ⟨9, 10, by decide⟩
def full : Counter := ⟨10, 10, by decide⟩

example : step almostFull = some full := by rfl
example : step full = none := by rfl

-- 外部输入先由调用方校验并构造合法的 Counter。
-- step 检查下一步是否可行，用成功分支的 h 构造结果。
-- 下游可直接使用 y.valid，并从 stepSpec 得到新旧上限的关系。

theorem stepWhenRoom (x : Counter) (room : x.value < x.cap) :
    ∃ y, step x = some y := by
  have h : x.value + 1 ≤ x.cap := room
  exact ⟨⟨x.value + 1, x.cap, h⟩, by simp [step, h]⟩

theorem stepWhenFull (x : Counter) (atCap : x.value = x.cap) :
    step x = none := by
  have h : ¬ x.value + 1 ≤ x.cap := by
    rw [atCap]
    exact Nat.not_succ_le_self x.cap
  simp [step, h]
```

**讲评要点**

- L1 与 L2 的差别在于两个条件能否同时使用。析取只保证其中一支，因此两个分支都要完成目标。
- R1 从 `b + a` 中减去 a，使用 `Nat.add_sub_cancel`。第一周从 `b - a` 加回 a 才需要额外的余额充足条件。请学生用 b = 2、a = 5 比较两种顺序。
- I2 选择 n 归纳，因为自然数加法对右侧参数递归，`tick` 也按次数递归。基本情形中两边都化简成 `tick b m`。
- `stepBound` 只使用了 `stepSpec` 的第二部分。如果删去第一部分，永远返回原账户的实现也会满足旧上限要求，实际更新量就失去了约束。
- `stepWhenRoom` 排除无条件拒绝。`stepWhenFull` 可作为调用者直接使用的规则，也能从成功规格、上限约束和自然数算术推导得到。

</details>

### 下周衔接

第三周把归纳对象从次数换成列表和树。课前想一想：若某个“排序”函数对所有输入都返回空列表，它能通过“输出有序”这项检查吗？再写一条可以排除这个错误的性质，并用带重复元素的输入检验它。

---

**核验范围**：课堂代码 1–6 已在 Lean 4.19.0 中检查。课堂代码 7–9 与附录参考解未编译验证。作业模板有意保留待完成的证明。
