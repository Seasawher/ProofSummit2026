import VersoSlides
import Slides.QA

open VersoSlides Talk

#doc (Slides) "Lean にまつわる疑問や誤解を解く" =>

# Lean にまつわる疑問や誤解を解く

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
* 宇宙空間に浮かぶ猫に Lean について解説させてみた
:::
:::fragment currentVisible (index := 6)
こっちも宇宙猫です {html}`<br>`
地上に戻ってきて
:::
:::::
:::::::

# 誤解が発生している

理解を伴わないまま Lean の知名度だけが上がってしまって {html}`<br>`
混乱が発生してる

:::fragment
じゃあ説明するしかないな！
:::

# 今回の目的

* 典型的なよくある疑問や誤解に {html}`<br>`
  答えていきます

* 「Lean、よくわからんが流行ってるぅ...😵‍💫」から {html}`<br>`
  ステップアップしましょう

# 自己紹介

%%%
state := some "divider"
%%%

# 自己紹介

:::::class "book-intro"
:::hstack
- 「ゼロから始める Lean 言語入門」{html}`<br>` の著者です
  - 最近増刷しました。ありがとう！

{image "images/lambdanote-lean-book.webp" (width := "100%")}[ゼロから始めるの書影]
:::
:::::

# 自己紹介

:::::class "fanbox-intro"
:::vstack
- 2冊目の Lean の本も書いています
  - 「ゼロから…」で出版を急いでいた都合で {html}`<br>`
    説明できなかった諸々を説明したい
  - 「ゼロから…」は数学系向けだったが {html}`<br>`
    新刊は数学を知らない層のための本にしたい
  - pixiv fanbox で進捗を報告しています {html}`<br>`
    (いつもありがとう)

{image "images/fanbox.png" (width := "20%")}[Pixiv Fanbox のプロフィール]
:::
:::::

# 自己紹介

- Proxima Technology 所属
  - 制御の会社です
  - Lean は業務に使いません

- 本業の研究者にできないことをしていきたい {html}`<br>`
  たとえば本を書くとか
  - 逆に言うと、研究者でもない人が {html}`<br>`
    書いた本を読んでくれてありがとう

# 本編

%%%
state := some "divider"
%%%

# Lean の動作原理

:::question
Lean でなぜ証明のチェックができるんですか？
:::

:::answer
一言で言えば、カリー・ハワード同型対応に基づいて {html}`<br>`
述語論理のチェックを型チェックに落とし込んでいます。

こんな説明で理解できるのは既にわかっている人だけだというのは承知しているのですが、
Leanが「プログラミング言語でもあり、証明支援系でもある」のは横着をしているわけではなくて、
この２つは自然に両立できるということが伝わって欲しいです。
:::

# CH 同型とは

:::question
カリー・ハワード同型対応ってなに？
:::

:::answer
論理とプログラムの間の直接的な対応関係のことです。

- 命題 `P` は型に
- `P` の証明は、型 `P` を持つ項に
- 含意 `A → B` は関数型に
- AND `A ∧ B` は型の直積に
- OR `A ∨ B` は型の直和に

それぞれ対応します。
:::

# CH 同型とは

:::question
カリー・ハワード同型対応ってなに？
:::


# 夕方の本棚には何冊ある？

本棚に残る本の数を求める関数を `onShelf` とします。

```lean -panel -stretch
def onShelf (start lent back : Nat) : Nat :=
  start - lent + back

example : onShelf 30 8 3 = 25 := by
  rfl
```

8 冊を引いてから 3 冊を足すと、答えは *25 冊* です。
