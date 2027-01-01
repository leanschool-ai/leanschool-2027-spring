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
