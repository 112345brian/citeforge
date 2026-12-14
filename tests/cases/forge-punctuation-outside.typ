// `punctuation: "outside"` overrides the style and the language.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge.with(punctuation: "outside")
#set bibliography(style: path("/tests/styles/apsa.csl"))

here: @art[title], then @doe99[title].

#[
  #set text(region: "GB")
  british: @art[title].
]

#bibliography(path("/tests/refs.bib"))
