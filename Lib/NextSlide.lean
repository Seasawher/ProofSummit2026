import VersoSlides

open Lean Lean.Elab Verso.Doc.Elab

namespace Talk

/-- 独立した段落 `%next%` で、直前のスライドの見出しだけを引き継ぐ。 -/
@[part_command Lean.Doc.Parser.Block.para]
meta def nextSlide : PartCommand
  | .para v => do
    let #[inline] := v.content | throwUnsupportedSyntax
    let some text := Lean.Doc.TextView.of inline | throwUnsupportedSyntax
    unless text.getVersoTextSource.trimAscii == "%next%" do throwUnsupportedSyntax
    unless (← readThe DocElabContext).genre.isConstOf ``VersoSlides.Slides do
      throwUnsupportedSyntax
    let some pos := v.stx.raw.getPos? | throwUnsupportedSyntax
    -- 小見出しがあっても、スライドの見出し（#）まで戻る。
    PartElabM.closePartsUntil 2 pos
    let slide := (← getThe PartElabM.State).partContext
    if slide.level == 0 then
      throwErrorAt v.stx "%next% の前にスライドの見出し（#）が必要です"
    PartElabM.closePartsUntil 1 pos
    PartElabM.push {
      rangeSyntax := v.stx
      selectionSyntax := v.stx
      expandedTitle := slide.expandedTitle
      metadata := none
      blocks := #[]
      priorParts := #[]
    }
  | _ => throwUnsupportedSyntax

end Talk
