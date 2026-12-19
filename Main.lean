import VersoSlides
import Slides

open VersoSlides

def main : IO UInt32 :=
  slidesMain
    (config := { theme := "night", progress := false })
    (doc := %doc Slides)
