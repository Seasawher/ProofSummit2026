import VersoSlides
import VersoUtil.BinFiles
import Slides

open VersoSlides
open Verso.BinFiles

-- フッターの左側は文書名、右側は表紙の最初の段落を使う。
private def talkTheme (doc : Verso.Doc.Part Slides) : CustomTheme :=
  let event := Id.run do
    let some cover := doc.subParts[0]?
      | return ""
    if cover.metadata.bind (·.state) != some "cover" then return ""
    let some (Lean.Doc.Block.para text) := cover.content[0]?
      | return ""
    return inlinesToPlainText text
  let cssString (s : String) := (Lean.Json.str s.trimAscii.toString).compress
  let title := inlinesToPlainText doc.title
  let footer := s!":root \{ --talk: {cssString title}; --event: {cssString event}; }\n"
  {
    stylesheet := {
      filename := "theme/talk.css"
      contents := ⟨footer ++ include_str "theme/talk.css"⟩
    }
    assets := ThemeAsset.fromDir (include_bin_dir "theme/fonts")
    highlightTheme := .github
  }

def main : IO UInt32 :=
  let doc := %doc Slides
  slidesMain
    (config := {
      theme := .custom (talkTheme doc)
      width := 1400
      height := 1050
      margin := 0
      center := false
      controls := false
      progress := false
      transition := "none"
    })
    (doc := doc)
