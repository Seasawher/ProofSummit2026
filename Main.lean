import VersoSlides
import VersoUtil.BinFiles
import Slides

open VersoSlides
open Verso.BinFiles

private def ogImage : ThemeAsset :=
  { filename := "theme/ogp.png", contents := include_bin "theme/ogp.png" }

-- Q&A のラベルや本文はラッパーとフラグメントの中にある。
private partial def paragraphs : Verso.Doc.Block Slides → Array String
  | .para xs =>
    let words := (inlinesToPlainText xs).split Char.isWhitespace |>.filter (!·.isEmpty)
    #[String.intercalate " " (words.map (·.toString) |>.toList)]
  | .concat blocks | .other _ blocks => blocks.flatMap paragraphs
  | _ => #[]

-- 最初の Q&A から質問と回答の先頭の段落をそのまま抜き出す。
private def qaExcerpt (slide : Verso.Doc.Part Slides) : Option String := do
  let #[q, a] := slide.content.take 2 | none
  let #[qLabel, question] := (paragraphs q).take 2 | none
  guard (qLabel == "Q.")
  let #[aLabel, answer] := (paragraphs a).take 2 | none
  guard (aLabel == "A.")
  return s!"{qLabel} {question} {aLabel} {answer}"

private def shareMetadata (doc : Verso.Doc.Part Slides) : Array Lean.Html :=
  let url := "https://seasawher.github.io/ProofSummit2026/"
  let title := inlinesToPlainText doc.title
  let cover := doc.subParts.find? fun slide => slide.metadata.bind (·.state) == some "cover"
  let lines := cover.map (·.content.flatMap paragraphs) |>.getD #[]
  let alt := String.intercalate " " (title :: lines.toList)
  let description := (doc.subParts.findSome? qaExcerpt).getD alt
  #[
    html%{<meta name="description" content={description} />},
    html%{<meta property="og:type" content="website" />},
    html%{<meta property="og:url" content={url} />},
    html%{<meta property="og:locale" content="ja_JP" />},
    html%{<meta property="og:title" content={title} />},
    html%{<meta property="og:description" content={description} />},
    html%{<meta property="og:image" content={url ++ ogImage.filename} />},
    html%{<meta property="og:image:type" content="image/png" />},
    html%{<meta property="og:image:width" content="1600" />},
    html%{<meta property="og:image:height" content="840" />},
    html%{<meta property="og:image:alt" content={alt} />},
    html%{<meta name="twitter:card" content="summary_large_image" />}
  ]

-- # は区切り、## と %next% は通常スライド。表紙など明示された state を優先する。
private def flattenSlides (doc : Verso.Doc.Part Slides) : Verso.Doc.Part Slides :=
  let pages := doc.subParts.flatMap fun part =>
    let metadata : SlideMetadata := part.metadata.getD {}
    let metadata := { metadata with state := metadata.state <|> some "divider" }
    let first : Verso.Doc.Part Slides := { part with metadata := some metadata, subParts := #[] }
    #[first] ++ part.subParts
  { doc with subParts := pages }

-- 表紙も総数に含め、番号だけ省く。
private def numberSlides (doc : Verso.Doc.Part Slides) : Verso.Doc.Part Slides :=
  let pages := doc.subParts.mapIdx fun i slide =>
    if slide.metadata.bind (·.state) == some "cover" then slide
    else
      let number : Verso.Doc.Block Slides :=
        .other (BlockExt.wrap #[("class", "page-number")])
          #[.para #[.text s!"{i + 1} / {doc.subParts.size}"]]
      { slide with content := slide.content.push number }
  { doc with subParts := pages }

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
    assets := (ThemeAsset.fromDir (include_bin_dir "theme/fonts")).push ogImage
    highlightTheme := .github
  }

def main : IO UInt32 :=
  let doc := flattenSlides (%doc Slides)
  slidesMain
    (config := {
      theme := .custom (talkTheme doc)
      extraHead := shareMetadata doc
      width := 1400
      height := 1050
      margin := 0
      center := false
      controls := false
      progress := false
      transition := "none"
    })
    (doc := numberSlides doc)
