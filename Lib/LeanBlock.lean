import VersoSlides

open Verso Doc Elab ArgParse
open VersoSlides (SlidesLeanBlockConfig panelFlag)

namespace Talk

-- stretch には panel と違って既定値を変えるオプションがない。
local instance : FromArgs SlidesLeanBlockConfig DocElabM where
  fromArgs := SlidesLeanBlockConfig.mk <$> fromArgs <*> panelFlag <*> .flag `stretch false

/-- Lean コードは既定で内容に合わせた高さで表示する。 -/
@[code_block] meta def lean : CodeBlockExpanderOf SlidesLeanBlockConfig := VersoSlides.lean

-- インラインの {lean} は引き続き VersoSlides のものを使う。
attribute [role lean] VersoSlides.leanInline

end Talk
