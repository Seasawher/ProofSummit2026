import VersoSlides
import Lib.Emoji
import Lib.LeanBlock
import Lib.QA

open VersoSlides hiding lean
open Talk

set_option verso.slides.panel false

#doc (Slides) "Lean にまつわる疑問や誤解を解く" =>

# Lean にまつわる {html}`<br>` 疑問や誤解を解く

%%%
state := some "cover"
%%%

Proof Summit 2026

2026 年 12 月 26 日

Proxima Technology / 理研AIP {html}`<br>`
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
よかったですね :meow-thumbsup:
:::

:::fragment (index := 2)
* いますぐ Lean を使おう
:::
:::fragment currentVisible (index := 2)
盛り上がってますね :meow-thumbsup:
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
* AI は間違えないし Lean は要らない
:::
:::fragment currentVisible (index := 6)
違う世界の人だ…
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

* 「Lean、よくわからんが流行ってるぅ… :meow-dizzy:」から {html}`<br>`
  ステップアップしましょう

# 自己紹介

%%%
state := some "divider"
%%%

# 自己紹介

:::::class "book-intro"
:::hstack
- 「ゼロから始める Lean 言語入門」{html}`<br>` の著者です
  - 最近増刷しました :meow-party: {html}`<br>`
    ありがとう！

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
  - 仕事で Lean は扱いません
  - （Lean の産業応用について意見を求められることが多いのになあ:meow-cry:）
  - 仕事で Lean を使ってる人はお話を聞かせてください

# Q & A

%%%
state := some "divider"
%%%

# Lean の動作原理

:::question
Lean でなぜ証明のチェックができるの？
:::

:::answer
一言で言えば、カリー・ハワード同型対応に基づいて {html}`<br>`
述語論理のチェックを型チェックに落とし込んでいます。

こんな説明で理解できるのは既にわかっている人だけだというのは承知しているのですが、
Leanが「プログラミング言語でもあり、証明支援系でもある」のは横着をしているわけではなくて、
この２つは自然に両立できるということを伝えたいんです。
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

:::answer
述語論理まで視野を広げると

- 全称量化 `∀ x, P x` は依存関数型に
- 存在量化 `∃ x, P x` は依存ペア型に
- 帰納法は再帰に

それぞれ対応します。
:::

# CH 同型とは

:::question
え、命題が型…？「ならば」は関数…？ {html}`<br>`
何…？本当に何…？
:::

:::answer
カリー・ハワード同型対応は悟りのようなところがあって、自分で書いてみるまではわからなくて当然だと思います。
:::

# CH 同型対応を書いてみよう

プログラムの世界において、関数 `f : A → B` に引数 `a : A` を適用すると `B` の項が得られる

```lean
variable (A B : Type) in

/-- 関数 f : A → B は A の項を B に送る -/
example (f : A → B) (a : A) : B :=
  f a
```

# CH 同型対応を書いてみよう

一方で論理の世界においては、`A → B` と `A` の２つの仮定があるなら、`B` を結論してよい {html}`<br>`
(モーダスポネンスと呼ばれる推論規則)

```lean
variable (A B : Prop) in

/-- A → B の証明 f に A の証明 a を適用すると、
B の証明が得られる -/
example (f : A → B) (a : A) : B :=
  f a
```

# CH 同型対応を書いてみよう

違う世界の話をしているようで、よく見ると形が全く同じ！

:::::::class "code-comparison"
:::::hstack
:::vstack
プログラム

```lean
variable (A B : Type) in

example (f : A → B) (a : A) : B :=
  f a
```
:::

:::vstack
論理

```lean
variable (A B : Prop) in

example (f : A → B) (a : A) : B :=
  f a
```
:::
:::::
:::::::

カリーハワード同型対応が言っているのは、 {html}`<br>`
これが偶然の一致ではないということ

# CH 同型対応を書いてみよう

再びプログラムの世界において。 {html}`<br>`
直積型 `A × B` の項はタプル `(a, b)` であって {html}`<br>`
そこから `A` の項と `B` の項をそれぞれ取り出せる。

```lean
variable (A B : Type)

/-- タプル t : A × B の第１成分を取り出すと、
A の項が得られる -/
example (t : A × B) : A := t.fst

/-- タプル t : A × B の第２成分を取り出すと、
B の項が得られる -/
example (t : A × B) : B := t.snd
```

# CH 同型対応を書いてみよう

一方論理の世界において。 {html}`<br>`
「A かつ B」の証明 `t : A ∧ B` を既に得ているのであれば、そこから `A` の証明と `B` の証明がそれぞれ得られる。

```lean
variable (A B : Prop)

/-- A ∧ B ならば A -/
example (t : A ∧ B) : A := t.left

/-- A ∧ B ならば B -/
example (t : A ∧ B) : B := t.right
```

# CH 同型対応を書いてみよう

これまたコードの雰囲気が一致

:::::::class "code-comparison"
:::::hstack
:::vstack
プログラム

```lean
variable (A B : Type)

example (t : A × B) : A := t.fst

example (t : A × B) : B := t.snd
```
:::

:::vstack
論理

```lean
variable (A B : Prop)

example (t : A ∧ B) : A := t.left

example (t : A ∧ B) : B := t.right
```
:::
:::::
:::::::

この調子で逐一全て対応している

君も出家して Lean 修行をして悟りを得よう！

# 証明支援系と他の言語の違い

:::question
今の話からするとカリー・ハワード同型対応って、 {html}`<br>`
型がある全ての言語に適用されるのでは？
じゃあ Haskell でも証明ができるってことだね？
:::

:::answer
いいえ。Haskell の型システムは矛盾しているので、証明支援系としては使えません。
なぜかというと、停止性チェッカーがなく、停止しない再帰を無制限に許すからです。

「カリー・ハワード同型対応は Lean に限らない」という気づきそのものは正しいです。
:::

# 再帰に制限をかける理由

:::question
なんで停止しない再帰を無制限に許すと矛盾が生じるの？
:::

:::answer
カリー・ハワード同型対応において矛盾 `False` に対応するのは空の型 `Empty` です。
停止しない再帰を無制限に許すと、空の型の項まで作れてしまうので矛盾します。

```lean -keep
unsafe def loop : Empty := loop
```
:::

# 再帰に制限をかける理由

`loop` の例はあまりに堂々巡りが過ぎてつまんないので、 {html}`<br>`
もっと実用的に登場しそうな例も挙げておきます

```lean
variable {α : Type} (as : Nat → Option α)

unsafe def firstSomeAux (start : Nat) : α :=
  match as start with
  | none => firstSomeAux (start + 1)
  | some a => a

/-- 数列 {as} が最初に some になる値を返す -/
unsafe def firstSome : α := firstSomeAux as 0

unsafe example : Empty := firstSome (fun _x => none)
```

# 停止しない再帰関数は禁止？

:::question
なるほど！つまり、Lean では再帰関数はすべて停止する必要があって、停止しない再帰関数は書けないってことだね！
:::

:::answer
*いいえ。* 停止しない再帰関数を「すべて」許すと矛盾しますが、停止しない再帰関数だからといって常に矛盾を導くわけではありません。
停止しない再帰関数であって、認めても矛盾しないものが（たくさん）存在します。
:::

# 停止しない再帰関数は禁止？

以下に、停止するとは限らない再帰関数であって、認めても矛盾しないものの例を示します

```lean
partial def explode (n : Nat) : Nat :=
  1 + explode n

/- 名前を定義に展開できなくなり証明に使えないだけで
認められてはいる -/
#reduce explode
```

この例のポイントは、`Nat` は空ではないということです

# 停止しない再帰関数は証明に使えない?

:::question
今度こそわかったぞ！停止するとは限らない再帰関数は、仮に矛盾を導かないとしても、証明には使えなくなるんだね！
:::

:::answer
*いいえ。* 停止するとは限らない再帰関数であっても、その性質を証明できるケースが（たくさん）存在します。
:::

# 停止しない再帰関数は証明に使えない?

以下は停止しないけど証明ができる例です

```lean
def findAux (P : Nat → Bool) (start : Nat) : Nat :=
  if P start then
    start
  else
    findAux P (start + 1)
partial_fixpoint

/-- 述語 P を満たす最小の自然数を求める -/
def find (P : Nat → Bool) : Nat := findAux P 0

/-- 最小の奇数は 1 -/
example : find (fun n => n % 2 == 1) = 1 := by cbv
```

# Lean は信頼できるのか

:::question
ソフトウェアにバグはつきものだよね。Lean の結果を数学者たちが信用しているのはどうして？
:::

:::answer
その通りで、Lean も誤りを犯すことはありえます。
それでも Lean が信頼できるとされているのは、「論理のチェックをする部分」が独立していて、多くの人たちに吟味されているからです。
この「論理のチェックをする部分」を *カーネル(kernel)* といいます。
:::

# カーネルが独立しているとは？

:::question
いくら Lean がオープンソースでいろんな人が見てるといっても、細部にまで十分に目は届かないのでは？
自動証明用のタクティクにバグがあったら矛盾が導けてしまうんじゃないの？
:::

:::answer
いいえ。カーネルにさえバグがなければ、タクティクにバグがあってもエラーになるだけで矛盾が出ることはありません。
「カーネルが独立している」というのはそういう意味です。
:::

# カーネルにバグはないのか？

:::question
「カーネルにさえバグがなければ」というけれど、実際カーネルにバグはないの？
:::

:::answer
実際にカーネルバグが突かれて、不正な証明が構成されたことがあります。2026年7月の「コラッツ予想の反証」が有名な例です。
しかし開発陣もカーネルバグを探していますし、意図的に突こうとしない限りカーネルバグに遭遇することはないと思ってよいです。
:::

# sorry が無ければよいのか

:::question
結論、`sorry` がなければ Lean の証明は信用していいんだよね？
:::

:::answer
*いいえ。* `sorry` が証明をスキップできてしまう抜け道であることは確かですが、`sorry` を使わなくたっていくらでも矛盾を示す方法はあります。

信頼できない人やAIが書いた Lean の証明を信用するためには、`comparator` によるチェックを行うのが gold standard です。
:::

# なんで Lean？

:::question
なんで Lean が流行ったんだろう。なんか急に流行り出したよね？
:::

:::answer
日本で大流行したのは2026年11月のリーマン予想の証明からですが、
実は2025年の時点で Lean は「AIを用いた数学的推論システムにおける事実上の標準」と評価されて ACM SIGPLAN 賞を与えられています。

ではなぜ、Lean は自動証明の研究における事実上の標準になったのかと遡っていくと…。
:::

:::answer
Lean を採用した自動証明の研究の中でも、2022年2月の Open AI による研究では著者たちが Lean を採用した理由を述べていて、
雑に要約すると「Mathlib の規模も大きいし、コミュニティも活発で、自動証明も強力だから」でした。
ではなぜ、コミュニティが活発だったのかと遡っていくと…。
:::

:::answer
Lean の開発者のレオナルド・デ・モウラ氏は、2020年12月から始まった Liquid Tensor Experiment が重要だと考えているようです。
これにより、Lean は最先端の数学も形式化できるということが示され、数学界からの注目が高まったのではないかと。

推測するしかないのですが、公式情報からできる妥当っぽい推測はこんな感じだと思います。
:::

# 他の証明支援系との比較

:::question
実際 Lean には、他の証明支援系と比較してどんな強みがあるんだろう？
:::

:::answer
よく言われるのは、アルゴリズム・UI・証明に必要なものが全て Lean だけで賄えるという点ですね。
欲しいものが Lean だけから全部手に入る、オールインワンなツールだと評されています。
:::

:::answer
* 高速な関数型言語であり
* IDE の手厚いサポートがあり
* 拡張された `do` 構文により {html}`<br>` ストレスなく手続き的プログラミングができて
* 既存の C ライブラリも利用できて
:::

:::answer
* メタプログラミングが同じ言語の中で自由にできて
* 証明支援系なので証明の信頼性も高く
* 自動証明が強力

…これを全部満たす言語が、Lean 以外にはないのです。
:::

# 謝辞

%%%
state := some "divider"
%%%

# Pixiv Fanbox の支援者様

いつもありがとうございます。

:::::::class "honor-board"
:::::vstack
:::class "supporters-large"
* *havia* さん
* *toro* さん
:::

* *hosh* さん
* *todaymint* さん
* *k16.shikano* さん
* *aclearworld* さん
* *Marie Salzburg* さん
:::::
:::::::

# 運営様

* 素敵な会を開催してくださりありがとうございます

* 私に発表を依頼してくださりありがとうございます

# ご清聴ありがとうございました

%%%
state := some "divider"
%%%
