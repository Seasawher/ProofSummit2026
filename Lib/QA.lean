import VersoSlides

open Verso Doc Elab
open Lean (quote)

namespace Talk

-- 複数の段落や箇条書きが入っても、ラベルは先頭に一度だけ付ける。
private meta def qaBlock (kind label : String) : DirectiveExpanderOf Unit := fun () stxs => do
  let body ← stxs.mapM elabBlock
  ``(Block.other (VersoSlides.BlockExt.wrap #[("class", $(quote ("qa " ++ kind)))]) #[
    Block.para #[Inline.text $(quote label)],
    Block.other (VersoSlides.BlockExt.wrap #[("class", "qa-body")]) #[$body,*]])

/-- 質問を暖色で表示し、先頭に Q. を付ける。 -/
@[directive] meta def question : DirectiveExpanderOf Unit := qaBlock "question" "Q."

/--
回答全体を次の送りで表示する。
質問の直後に `:::answer` を並べると、送るたびに回答が切り替わる。
-/
@[directive] meta def answer : DirectiveExpanderOf Unit := fun () stxs => do
  let block ← qaBlock "answer" "A." () stxs
  ``(Block.other (VersoSlides.BlockExt.fragment none none) #[$block])

end Talk
