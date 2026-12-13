// A format written in Typst: no CSL file anywhere.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge

#let mine = sys.inputs.at("style", default: "apsa")
#set bibliography(style: if mine == "ieee" {
  custom-style(cite: (part.number(), ", p. ", part.locator(label: none)), brackets: ("[", "]"), numeric: true)
} else if mine == "chicago-notes" {
  custom-style(
    cite: (part.author(form: "long"), ", ", part.title(italic: true), ", ", part.locator()),
    brackets: ("", "."),
    note: true,
  )
} else if mine == "apa" {
  custom-style(cite: (part.author(and-word: "symbol"), ", ", part.year(), ": ", part.locator(label: "always")), page-ranges: "chicago")
} else if mine == "nature" {
  custom-style(cite: (part.number(),), brackets: none, between: ",", superscript: true, numeric: true)
} else {
  custom-style(
    cite: (part.author(smallcaps: true), " ", part.year(), " | ", part.locator()),
    brackets: ("⟨", "⟩"),
    between: " + ",
  )
})

plain: @doe99 @smith2004

locator: @smith2004[p. 319-320] | @smith2004[chap. 2]

pandoc: @doe99[see @, p. 3] | @doe99[-@, p. 3] | @doe99[=@, p. 3] | @doe99[p. 3; also @smith2004, chap. 1]

in text: @doe99[p:p. 3] | @doe99[ps:]

tuned: @smith2004[#tune(hide: "year") p. 3]

#bibliography(path("/tests/refs.bib"))
