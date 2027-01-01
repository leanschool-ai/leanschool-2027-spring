# 第三周｜递归算法与规格完整性

[课堂代码](./Examples/Week03.lean) · [作业模板](./Assignments/Week03.lean) · [讲师参考解](./Solutions/Week03.lean)

**带练提交（总评 2%）**　排序弱规格反例与修订。课堂产出 1 分，解释理由或修正过程 1 分。独立于课后作业评分。

[课程大纲](./Lean4-Six-Week-Syllabus.md) · [教材](./hitchhikers_guide_2026_lmu_desktop.pdf)（页码按印刷版）

本讲 Lean 示例未在本地编译。课堂代码顺序使用，作业模板与参考解二选一。

> 一份钱包流水有三笔金额 [5, 2, 5]。排序后变成 [2, 5]。它有序、没有陌生金额，为什么财务对账仍会失败？

本周从第二周对次数的归纳过渡到对数据结构和推导证据的归纳。结课前要能独立找到一个辅助引理，并给弱规格构造反例。

**阅读**　§§5.1–5.4、5.7–5.9（第 57–74 页选读），§§6.1–6.5（第 79–90 页）。导读 §§12.3、12.5（第 167–175 页）。课前画出列表与二叉树的构造器，标出递归字段。

## 直播一｜如何找到归纳假设（90 分钟）

### 00–20 分钟 · 从定义预测证明

让学生先手算反转 [1,2,3]。每一步取出表头，先处理尾部，再把原来的头放在结果末尾。让一名学生负责写定义，另一名学生预测空列表和非空列表各需几个归纳假设。

```lean
def rev {α : Type} : List α → List α
  | [] => []
  | x :: xs => rev xs ++ [x]

#eval rev [1,2,3]

theorem revLength {α : Type} (xs : List α) :
    (rev xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [rev, ih]
```

暂停在 cons 分支。板书 `(rev xs ++ [x]).length`，依次用拼接长度、单元素长度和 ih 化简。问：长度相同能排除原样返回吗？不能。

### 20–55 分钟 · 从卡住的目标反推引理

先只写下面第二条定理到归纳步骤。展开内层 rev 后，待处理的是 `rev (rev xs ++ [x])`。外层输入的首个构造器未知，不能直接展开。把这个障碍抽成关于任意两个列表的命题。

```lean
theorem revAppend {α : Type} (xs ys : List α) :
    rev (xs ++ ys) = rev ys ++ rev xs := by
  induction xs with
  | nil => simp [rev]
  | cons x xs ih => simp [rev, ih, List.append_assoc]

theorem revTwice {α : Type} (xs : List α) :
    rev (rev xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [rev, revAppend, ih]
```

请搭档解释拼接顺序为什么颠倒。用 xs=[1,2]、ys=[3] 排除错误方向。再讨论为什么对 xs 归纳比对 ys 直接：拼接按左侧列表递归。

### 55–80 分钟 · 规则归纳

定义一个只允许逐笔记账的关系。每个构造器都是生成合法证据的一条规则。

```lean
inductive Total : List Nat → Nat → Prop where
  | empty : Total [] 0
  | post (a : Nat) {xs : List Nat} {n : Nat} :
      Total xs n → Total (a :: xs) (a + n)

example : Total [2, 5] 7 := Total.post 2 (Total.post 5 Total.empty)

theorem totalSound {xs : List Nat} {n : Nat} (h : Total xs n) :
    xs.sum = n := by
  induction h with
  | empty => rfl
  | post a prev ih => simp [ih]
```

先画出空证据、记入 5、记入 2 的推导树。对 h 归纳时，规则同时限定列表和金额。对列表单独归纳时，仍要分析 h 才能知道 n 如何形成。让学生指出 prev 是前一段推导，ih 是关于那段推导的结论。

### 80–90 分钟 · 离场检查

给出一个二叉节点，左右各有一棵子树。问镜像两次的证明需要几个归纳假设，能否用 cases 代替 induction？答案是两个。单独分类只展开节点形状，无法获得两棵子树的归纳结论。

## 直播二｜如何检验规格（90 分钟）

### 00–30 分钟 · 攻击排序规格

分组逐条检查，先隐藏最后一列。

| 对 [5,2,5] 的输出 | 已满足 | 遗漏 |
|---|---|---|
| [] | 有序 | 所有输入都丢失 |
| [2,2,5] | 有序、等长、元素集合相同 | 重数改变 |
| [5,2,5] | 排列关系成立 | 没排序 |
| [2,5,5] | 有序且为原列表的排列 | 若有交易 ID，仍需另行定义稳定性 |

让学生分别用一句话描述“任意较早元素不大于较晚元素”和“每种金额的出现次数不变”。对应 Lean 中的 Pairwise 与 Perm。

### 30–60 分钟 · 从插入步骤得到整个排序

```lean
def put (a : Nat) : List Nat → List Nat
  | [] => [a]
  | b :: bs => if a ≤ b then a :: b :: bs else b :: put a bs

def sortTx : List Nat → List Nat
  | [] => []
  | a :: xs => put a (sortTx xs)

def SortSpec (xs ys : List Nat) : Prop :=
  ys.Pairwise (· ≤ ·) ∧ ys.Perm xs

#eval sortTx [5,2,5]
```

白板演示插入 4 到 [2,5]。递归分支保留头 2，需要证明 2 仍小于等于插入后的每个元素。只知道尾部有序并不足够，还要知道新元素来自哪里。提示先证排列，再用排列迁移成员关系。

### 60–80 分钟 · 数据抽象与第 12 章

比较 [2,5]、[5,2]、[2,5,5]。按排列等价，前两个表示同一多重集。按成员相同，三个表示同一集合。若按排列取商，求和在等价表示之间保持不变，可作为商上的操作；取首项会因顺序而变，不能直接提升。

导读选择公理。已知某个满足条件的结果存在时，可以在逻辑中选取见证。若定义依赖不可计算的选择，不能因此得到能用 #eval 执行的排序算法。让学生分别指出 sortTx、SortSpec 和存在性证明在工程中的用途。

### 80–90 分钟 · 快问快答

两次应用得到原值能刻画反转吗？恒等函数也满足。如何进一步约束？可与独立的 List.reverse 比较，或同时约束空列表和非空列表的行为。

## 在线带练｜插入排序评审（90 分钟）

- **0–15 分钟**　列空列表、重复值、逆序三类测试。把比较条件改为严格小于，讨论为何金额相同的记录需要 ID 才能观察相对顺序。
- **15–45 分钟**　A 组证明排列分支，B 组在纸上推导有序分支，标明用到的下界与成员关系。
- **45–70 分钟**　交换结论。尝试用以下桥接定理把局部规则组合成全局规格。两个参数是待证明的义务，不能把带有这两个假设的定理当作无条件验证结果。
- **70–90 分钟**　每组提交弱规格、反例和新增约束。演示删除所有重复值时哪条性质失败。

```lean
theorem combineSort
    (ordered : ∀ (a : Nat) (ys : List Nat), List.Pairwise (· ≤ ·) ys →
      (put a ys).Pairwise (· ≤ ·))
    (perm : ∀ a ys, (put a ys).Perm (a :: ys))
    (xs : List Nat) : SortSpec xs (sortTx xs) := by
  induction xs with
  | nil => exact ⟨.nil, .nil⟩
  | cons a xs ih =>
    exact ⟨ordered a _ ih.1, (perm a _).trans (.cons a ih.2)⟩
```

## 作业｜Week03.lean

使用页首模板。三项必做，排序为附加挑战。第三周起，每组把结课项目放入独立仓库，记录构建入口，并试跑一次 CI 或手工复现构建。

### A · 结构归纳（3 分）

对 Tree 证明镜像保持叶子数量、镜像两次恢复原树。请在注释里写出左右子树的两条归纳假设，并说明为什么计数需要加法交换律。两条定理互相独立。

### B · 钱包流水与规则归纳（4 分）

用 Total 的推导证据证明 ledgerSound，再把它作为辅助引理证明总额唯一。不得新增公理或直接假设 soundness。提交时保留两条定理。

| 停顿点 | 目标如何变化 |
|---|---|
| 对 h 归纳 | 获得空流水与记入一笔两个目标 |
| empty | foldr 在空列表上返回初值 0 |
| post | 目标化为 a + 旧流水的折叠值 = a + 旧金额 |
| totalUnique | 两次 ledgerSound 的左侧相同，先反向使用第一条，再连接第二条 |

若 ih 无法重写，先检查是否展开了 foldr 的一层。对 xs 归纳会丢失金额是怎样产生的，退回去观察证据 h 的索引。

### C · 攻击规格（1 分）

提交一个通过两条树性质的错误实现、一个非对称树反例和一条加强规格。附加挑战：证明插入排序的 ordered 与 perm，使用 combineSort 组合。不得用未证明的假设代替两个引理。

<details><summary>讲师讲评</summary>

恒等函数通过计数与双重镜像。左右叶子分别为 1、2 时，它没有交换左右。可以要求镜像后叶序列等于原序列的反转。对流水而言，ledgerSound 是连接推导证据和可执行计算的桥梁。完整必做证明见页首参考解。

</details>

### 项目提案（2 分）

**项目里程碑 1**　提交一页项目提案，包含用户需求、函数签名、两条 Lean 定理声明、输入假设、一个错误实现和暂不验证的性质。下周将其中一条改写为状态或表示不变量。

**评分**　共 10 分，折合总评 6%。项目提案在本周计分，结课时按最终实现重新验收，不重复计算提案分。
