# 第五周｜Hoare 逻辑与循环验证

[课堂代码](./Examples/Week05.lean) · [作业模板](./Assignments/Week05.lean) · [讲师参考解](./Solutions/Week05.lean)

**带练提交（总评 2%）**　循环的三个验证条件草稿。课堂产出 1 分，解释理由或修正过程 1 分。独立于课后作业评分。

[课程大纲](./Lean4-Six-Week-Syllabus.md) · [教材](./hitchhikers_guide_2026_lmu_desktop.pdf)（页码按印刷版）

本讲 Lean 示例未在本地编译。课堂代码顺序使用，作业模板与参考解二选一。

**阅读**　复习 §§9.2–9.4，精读 §§10.1–10.7（第 141–150 页），导读 §10.8（第 151–152 页）。本周先在纸上推导规则，再用一个可独立阅读的 Lean 大步语义模型完成循环证明。教材专用的 vcg 需要配套定义，作业不依赖它。

## 直播一｜从后置条件反推程序契约（90 分钟）

### 00–20 分钟 · 再看第四周的守恒定理

让学生比较“每次转账都守恒”和“每次循环迭代都守恒”。转账完成后可以直接观察结果，循环还需要说明什么时候退出。板书部分正确性三元组 {P} C {Q}。任意初态满足 P，且有 C 从初态到终态的执行证据，就能推出终态满足 Q。

用永远执行的 while true do skip 提问：后置条件为 False 的部分正确性三元组能否成立？可以，因为没有终止执行作为前提。全正确性还要求从合规初态出发必然终止。

### 20–45 分钟 · 交换两个变量（§10.4）

旧值记为常量 a 和 b，程序变量为 x、y、tmp。从表格末行往上读。每次穿过赋值，把后置条件中被赋值的变量替换成右侧表达式。

| 执行位置 | 此时需要成立 |
|---|---|
| tmp := x 之前 | y = b ∧ x = a |
| x := y 之前 | y = b ∧ tmp = a |
| y := tmp 之前 | x = b ∧ tmp = a |
| 结束 | x = b ∧ y = a |

**现场改错**：删去 tmp，执行 x := y 后再执行 y := x。用 a=2、b=7 得到 7、7。反向替换会要求初态 y 同时等于 a 和 b。让学生解释为何只测 a=b 会漏掉错误。

### 45–65 分钟 · 三种组合方式

| 规则 | 课堂练习 | 验证义务 |
|---|---|---|
| 顺序 | 先 x 加一，再 y 取 x | 选取前半段能保证、后半段能使用的中间断言 |
| 条件 | 将较大的自然数赋给 z | 分别在 P ∧ guard 和 P ∧ ¬guard 下证明同一个后置条件 |
| 后果 | 已知输出恰为 10，要求至少为 8 | 新前提推出旧前提，旧后置推出新后置 |

**同伴练习**：给出 `if x ≤ y then z := y else z := x`，规格仅写 x ≤ z 且 y ≤ z。错误实现 z := x + y 也可能满足。补上 z 等于 x 或 y。请两组分别证明两个分支。

### 65–82 分钟 · 第一次遇到循环不变量

对自然数程序 `while n ≠ 0 do n := n - 1; m := m + 1`，取初值 n₀=3、m₀=4。每行只观察循环头。

| n | m | n + m | 能否退出 |
|---:|---:|---:|---|
| 3 | 4 | 7 | 否 |
| 2 | 5 | 7 | 否 |
| 1 | 6 | 7 | 否 |
| 0 | 7 | 7 | 是 |

让学生提出三个候选不变量。n=3 第一次迭代后被破坏；n≥0 一直成立但无法给出 m 的最终值；n+m=n₀+m₀ 同时满足初始化、迭代保持和退出推论。特别指出两条赋值之间总和暂时少 1，不变量只要求在约定的循环头成立。

### 82–90 分钟 · 语言对照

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

## 直播二｜把不变量写成 Lean 证明（90 分钟）

### 00–20 分钟 · 用规则描述一次完整运行

把循环一般化，每轮向 m 增加 k。Run k n m r 表示从 n、m 出发执行到退出，结果累加器为 r。退出规则把 n 固定为 0，迭代规则把非零自然数写成后继。该模型只编码这一个循环，教材 §9.2 的语言还能表达任意语句组合。

```lean
inductive Run (k : Nat) : Nat → Nat → Nat → Prop where
  | done (m : Nat) : Run k 0 m m
  | more {n m r : Nat} : Run k n (m + k) r → Run k (n + 1) m r

example : Run 1 2 4 6 := .more (.more (.done 6))
```

让学员把最后一行从内向外读为 Run 1 0 6 6、Run 1 1 5 6、Run 1 2 4 6。提醒先后参数中只有 k 是整个关系的固定参数。

### 20–45 分钟 · 局部条件与整体结论

```lean
def potential (k n m : Nat) := m + k * n

theorem keep (k n m : Nat) :
    potential k n (m + k) = potential k (n + 1) m := by
  unfold potential
  rw [Nat.mul_succ]
  omega

theorem partialRun {k n m r : Nat} (h : Run k n m r) :
    r = potential k n m := by
  induction h with
  | done m => simp [potential]
  | more prev ih => exact ih.trans (keep _ _ _)
```

先让学生把 keep 两边解释成“下一轮”和“当前轮”。乘法展开后，k*n 作为共同项出现，剩下只是加法重排。若自动化卡住，先检查乘法是否已展开。证明 partialRun 时对执行证据归纳，ih 负责剩下的循环，keep 负责刚刚完成的一步。

### 45–65 分钟 · 终止性与正确性分开证明

```lean
theorem finishes (k n m : Nat) : ∃ r, Run k n m r := by
  induction n generalizing m with
  | zero => exact ⟨m, .done m⟩
  | succ n ih =>
    obtain ⟨r, hr⟩ := ih (m + k)
    exact ⟨r, .more hr⟩

theorem resultExists (k n m : Nat) :
    ∃ r, Run k n m r ∧ r = potential k n m := by
  obtain ⟨r, hr⟩ := finishes k n m
  exact ⟨r, hr, partialRun hr⟩
```

**停顿题**：去掉 generalizing m 后，ih 只适用于原来的 m，递归调用需要 m+k。请把更强的归纳假设完整写出。这里每步唯一且 n 下降；在允许非确定性的系统中，存在一条终止路径不足以推出所有运行终止。

### 65–90 分钟 · 生成验证条件（§§10.6–10.7）

用教材第 150 页的 ADD_correct_vcg 投屏。先定位带注释的 invWhileDo，再定位证明末行 `vcg <;> aesop`。若课程仓库配有教材代码，可先只运行 vcg 展示子目标。没有配套工程时按下表手工生成，使用课堂 keep 和 partialRun 对照。

| 输入 | 生成的逻辑问题 | 如何完成 |
|---|---|---|
| 初始断言 | 初态能否推出 I？ | 代入初值 |
| I 与非零守卫 | 执行循环体后 I 是否仍成立？ | 反向替换，排除自然数减法截断 |
| I 与退出条件 | 能否推出目标？ | 代入 n=0，化简 |

自动化能处理已表达的条件。若把 I 写成 True，保存性容易通过，退出目标却缺少 m 的信息。让学员解释为什么更换策略不能解决这一缺失。

## 在线带练｜从执行证据到 Hoare 三元组（90 分钟）

使用[教学框架](./Library/Hoare.lean)。模板已内嵌同一份定义，二者无需同时导入。框架通过 Lean 定理生成子目标，教材专用 vcg 仅作对照。

### 00–20 分钟 · 读懂 Hoare

Cmd 是初态与终态之间的关系。展开 Hoare 后得到 `∀ s t, P s → c s t → Q t`。把第四周的 Reach 与这里的一次完整执行比较。若找不到终止证据，三元组仍可成立。请同伴指出不能从部分正确性直接推出的结论。

### 20–40 分钟 · 顺序与赋值

先用 updateRule 验证一次赋值。下面片段接在框架末尾，运行前先预测每一步目标。

```lean
open School
example (a : Nat) : Hoare (fun s => s.x = a) save
    (fun s => s.tmp = a) := by
  unfold save
  apply updateRule
  intro s h
  exact h
```

写出 save 和 copyY 之后仍可用的事实。用 seqRule 的 M 参数指定中间断言。若后续需要旧 x，而断言里没有保留 tmp 的值，最后一次赋值将缺少依据。

### 40–65 分钟 · 批量处理钱包回执

x 是待处理笔数，y 是累计入账金额，每笔固定 2。只验证无失败、无余额上限的批次。取 x=3、y=4，列出所有循环头状态。学员独立提出一个量，在每次迭代后保持不变，且能在退出时确定最终金额。将原 Run 的参数与 Store 的字段逐一对应。

### 65–90 分钟 · 三个验证条件

在模板里填写 inv，然后观察 apply loopVC 后的三个子目标。初始化把 x、y 代入初值；保持性要保留非零守卫，防止自然数减法截断；退出时由守卫为假得 x=0。先尝试把不变量设为 True，再观察最后一个目标缺失的信息。提交三条验证条件的草稿和一次修订理由。

## 作业｜Week05.lean

- **交换变量（3 分）**　用 seqRule 和 updateRule 证明 swapCorrect。提交两处中间断言。
- **循环（4 分）**　独立定义 inv（1 分），用 loopVC 分别证明初始化、保持、退出（各 1 分）。保留给定程序与后置条件，不可将结论写入前提。
- **失败分析（2 分）**　记录一次未能解决的目标，区分规格过弱、引理缺失和程序错误，并给出修复。
- **终止性说明（1 分）**　解释哪个自然数量严格下降，说明该三元组本身为何不蕴含终止。选做完整终止证明或把每次增量改为当前 x，验证前 n 项和。

<details><summary>讲师讲评</summary>

循环头应保持 y + 2*x = m + 2*n，其中 n、m 是初值。将 x 写成 t+1 可得 (y+2)+2*t = y+2*(t+1)。退出时 x 为零。若只要求 y 不减，无法确定最终入账金额。选做求和可用 2*y + x*(x+1) 保持不变，建议先提供相邻两项之差的算术引理。完整必做证明见页首参考解。

</details>

**评分**　共 10 分，折合总评 6%。

**项目里程碑 3**　交换项目仓库，检查定理前提是否可满足、失败路径是否覆盖、核心证明是否无占位。准备一份可复现的错误改动和一页验证范围说明。下周带着这两项参加彩排。
