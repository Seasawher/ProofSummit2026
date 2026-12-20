import VersoSlides

open Verso Doc Elab ArgParse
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

structure AnswerArgs where
  timing : Option Lean.Ident

meta instance : FromArgs AnswerArgs DocElabM where
  fromArgs := AnswerArgs.mk <$> (some <$> .positional `timing .ident <|> pure none)

/-- 回答全体を次の送りで表示する。`:::answer sync` なら質問と同時に表示する。 -/
@[directive] meta def answer : DirectiveExpanderOf AnswerArgs := fun args stxs => do
  let block ← qaBlock "answer" "A." () stxs
  match args.timing with
  | none => ``(Block.other (VersoSlides.BlockExt.fragment none none) #[$block])
  | some timing =>
    unless timing.getId == `sync do
      throwErrorAt timing "answer の引数には sync を指定するか、引数を省略してください"
    return block

end Talk
