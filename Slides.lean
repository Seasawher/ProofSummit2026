import VersoSlides

open VersoSlides

#doc (Slides) "Lean 誤解ミュージアム" =>

# Lean 誤解ミュージアム

%%%
state := some "cover"
%%%

Proof Summit 2026

2026 年 12 月 26 日

井上 亜星

# Lean 流行ってますね

アルポゲ先生がリーマン予想を証明して以来 {html}`<br>`
Lean が大流行してますね

# X から中継

:::::::class "live-comments"
:::::hstack
:::fragment (index := 1)
* Lean でバグを見つけました！
:::
:::fragment currentVisible (index := 1)
よかったですね :)
:::

:::fragment (index := 2)
* いますぐ Lean を使おう
:::
:::fragment currentVisible (index := 2)
盛り上がってますね 👍
:::

:::fragment (index := 3)
* いますぐ Lean をやめろ
:::
:::fragment currentVisible (index := 3)
反発している人もいますね…
:::

:::fragment (index := 4)
* Lean で作れば {html}`<br>` バグは根絶できる！
:::
:::fragment currentVisible (index := 4)
強い主張～！ {html}`<br>`
バグはゴキブリよりしぶといよ
:::

:::fragment (index := 5)
* Lean は人間には読めない
:::
:::fragment currentVisible (index := 5)
そんな悲しいこと言うなよ…
:::

:::fragment (index := 6)
* 宇宙空間に浮かぶ猫に Lean について解説させる
:::
:::fragment currentVisible (index := 6)
こっちも宇宙猫です {html}`<br>`
地上に戻ってきて
:::
:::::
:::::::

# 本の数を計算してみよう

%%%
state := some "divider"
%%%

# 夕方の本棚には何冊ある？

本棚に残る本の数を求める関数を `onShelf` とします。

```lean -panel -stretch
def onShelf (start lent back : Nat) : Nat :=
  start - lent + back

example : onShelf 30 8 3 = 25 := by
  rfl
```

8 冊を引いてから 3 冊を足すと、答えは *25 冊* です。
