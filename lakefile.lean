import Lake

open Lake DSL

package ProofSummit2026

require «verso-slides»
  from git "https://github.com/leanprover/verso-slides.git"
    @ "218c01691939c35d094b48d82a6f5026a31eebe9"

input_dir emojiFiles where
  path := "emojis"

lean_lib Slides where
  globs := #[.one `Slides, .submodules `Lib]
  needs := #[emojiFiles]
  allowNonModules := true

input_dir themeFiles where
  path := "theme"

@[default_target]
lean_exe slides where
  root := `Main
  needs := #[themeFiles]
  allowNonModules := true
