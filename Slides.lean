import VersoSlides

open VersoSlides

#doc (Slides) "図書室に残った本は何冊？" =>

# Lean で解いてみよう{html}`<br>`図書室に残った本は何冊？

%%%
state := some "cover"
%%%

Proof Summit 2026

2026 年 ○ 月 ○ 日

山田 太郎

# ある日の図書室

* 朝、本棚には 30 冊の本が並んでいました。
* 昼休みに、子どもたちが 8 冊借りていきました。
* 放課後には、昨日貸し出した本が 3 冊戻ってきました。

# 本の数を計算してみよう

%%%
state := some "divider"
%%%

# 夕方の本棚には何冊ある？

本棚に残る本の数を求める関数を `onShelf` とします。

```lean -panel -stretch
def onShelf (start lent back : Nat) : Nat :=
  start - lent + back

example : onShelf 30 8 3 = 25 := rfl
```

8 冊を引いてから 3 冊を足すと、答えは *25 冊* です。
