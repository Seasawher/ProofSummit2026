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
    -- ### 以下の小見出しを閉じ、# または ## の見出しを引き継ぐ。
    PartElabM.closePartsUntil 3 pos
    let slide := (← getThe PartElabM.State).partContext
    if slide.level == 0 then
      throwErrorAt v.stx "%next% の前にスライドの見出し（#）が必要です"
    -- # の直後でも、次のページは ## と同じ通常スライドにする。
    PartElabM.closePartsUntil 2 pos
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
