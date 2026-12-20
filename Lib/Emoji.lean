import VersoSlides
import Verso.Doc.Lsp
import Lean.Server.Requests

open Lean Lean.Elab Verso Verso.Doc Verso.Doc.Elab

namespace Talk.Emoji

private structure Emoji where
  code : String
  path : String

-- Verso の通常テキスト中で特別な意味を持つ文字は、補完時にもエスケープする。
private def escapeName (name : String) : String :=
  name.foldl (init := "") fun s c =>
    if "_*[]{}`\\".contains c then (s.push '\\').push c else s.push c

-- 同じ名前の画像が複数あるときだけ拡張子まで指定する。
private def emojis : IO (Array Emoji) := do
  let dir : System.FilePath := "emojis"
  unless ← dir.isDir do return #[]
  let files ← (← dir.readDir).filterM fun e => do
    return (VersoSlides.mimeType e.path).isSome && !(← e.path.isDir)
  let mut seen : Std.HashSet String := {}
  let mut duplicates : Std.HashSet String := {}
  for file in files do
    let stem := file.path.fileStem.getD file.fileName
    if seen.contains stem then duplicates := duplicates.insert stem
    seen := seen.insert stem
  return files.map fun file =>
    let stem := file.path.fileStem.getD file.fileName
    let name := if duplicates.contains stem then file.fileName else stem
    { code := ":" ++ escapeName name ++ ":", path := file.path.toString }

-- 位置はエスケープを解除する前の UTF-8 バイト位置。日本語の直後でも範囲がずれない。
private def colons (s : String) : Array String.Pos.Raw := Id.run do
  let mut out := #[]
  let mut escaped := false
  for ⟨p, h⟩ in s.positions do
    let c := p.get h
    if !escaped && c == ':' then out := out.push p.offset
    escaped := !escaped && c == '\\'
  return out

private def preview (emoji : Emoji) (src : String) : String :=
  s!"`{emoji.code}`\n\n![emoji]({src})"

private meta def render (emoji : Emoji) (ref : Syntax) : DocElabM Term := do
  if Lean.Elab.inServer.get (← getOptions) then
    if let some src ← VersoSlides.mkDataUri emoji.path then
      -- 画像はローカルで一度だけ読み、Infoview とホバーに同じデータ URI を渡す。
      withRef ref <| VersoSlides.saveRemoteImagePreview src emoji.code
      Hover.addCustomHover ref (.markdown (preview emoji src))
  ``(Inline.other (VersoSlides.InlineExt.image (VersoSlides.ImgSrc.projectRelative $(quote emoji.path))
      $(quote emoji.code) none none (some "emoji")) #[])

private meta def plain (raw : String) : DocElabM Term := do
  let text : Lean.Doc.VersoText := ⟨Syntax.mkLit Lean.Doc.versoTextKind raw⟩
  ``(Inline.text $(quote text.getVersoText))

/-- 通常の本文だけで `:meow-thumbsup:` を展開し、コードや URL はそのままにする。 -/
@[inline_expander Lean.Doc.Parser.Inline.text]
meta def expand : InlineExpander
  | .text v => do
    let raw := v.getVersoTextSource
    unless raw.contains ':' do throwUnsupportedSyntax
    let marks := colons raw
    unless marks.size ≥ 2 do throwUnsupportedSyntax
    let images ← emojis
    let base := v.stx.raw.getPos?.getD 0
    let mut parts := #[]
    let mut prev : String.Pos.Raw := 0
    for a in marks, b in marks.drop 1 do
      if a < prev then continue
      let stop := b + ':'
      let code := a.extract raw stop
      let some image := images.find? (·.code == code) | continue
      if prev < a then parts := parts.push (← plain (prev.extract raw a))
      let ref := Syntax.atom (.synthetic (a.offsetBy base) (stop.offsetBy base) true) code
      parts := parts.push (← render image ref)
      prev := stop
    if parts.isEmpty then throwUnsupportedSyntax
    if prev < raw.rawEndPos then parts := parts.push (← plain (prev.extract raw raw.rawEndPos))
    ``(Inline.concat #[$parts,*])
  | _ => throwUnsupportedSyntax

open Lean.Server Lean.Lsp Lean.Server.RequestM

-- Lean コードやディレクティブの引数で通常の補完を横取りしない。
private def completionRange? (cmd : Syntax) (text : FileMap) (pos : String.Pos.Raw) :
    Option Syntax.Range := do
  for stx in cmd.topDown do
    unless stx.isOfKind Lean.Doc.versoTextKind do continue
    let some r := stx.getRange? | continue
    unless r.start < pos && pos ≤ r.stop do continue
    let raw := r.start.extract text.source pos
    let start := (← (colons raw).back?).offsetBy r.start
    let rest := pos.extract text.source r.stop
    if let some endPos := (colons rest)[0]? then
      return ⟨start, endPos.offsetBy pos + ':'⟩
    return ⟨start, pos⟩
  none

private meta def complete (p : CompletionParams) (prev : RequestTask ResolvableCompletionList) :
    RequestM (RequestTask ResolvableCompletionList) := do
  let doc ← readDoc
  let text := doc.meta.text
  let pos := text.lspPosToUtf8Pos p.position
  bindWaitFindSnap doc (·.endPos ≥ pos) (pure prev) fun snap => do
    let some span := completionRange? snap.stx text pos | return prev
    let typed := span.start.extract text.source pos
    let images ← emojis
    -- 名前の途中なら閉じコロンまで置換する。後続の本文や別の絵文字は残す。
    let stop := Id.run do
      if span.stop == pos then return pos
      let name := span.start.extract text.source (span.stop.prev text.source)
      if images.any (·.code.startsWith name) then return span.stop
      return pos
    let range := (Syntax.Range.mk span.start stop).toLspRange text
    let items := images.filterMap fun e =>
      if !e.code.startsWith typed then none else some {
        label := e.code
        detail? := some e.path
        kind? := some .file
        textEdit? := some { newText := e.code, insert := range, replace := range }
        data? := some { uri := doc.meta.uri, pos := p.position }
      : ResolvableCompletionItem }
    if items.isEmpty then return prev
    return .pure { items, isIncomplete := true }

-- 候補を列挙するたびに全画像を転送せず、選択中の候補だけをプレビューする。
private meta def resolve (item : CompletionItem) (prev : RequestTask CompletionItem) :
    RequestM (RequestTask CompletionItem) := do
  unless item.kind? == some .file && item.label.startsWith ":" do return prev
  let some image := (← emojis).find? (·.code == item.label) | return prev
  let some src ← VersoSlides.mkDataUri image.path | return prev
  return .pure { item with documentation? := some ⟨.markdown, preview image src⟩ }

meta initialize
  chainLspRequestHandler "textDocument/completion" CompletionParams ResolvableCompletionList complete
  chainLspRequestHandler "completionItem/resolve" CompletionItem CompletionItem resolve

end Talk.Emoji
