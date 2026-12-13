// `empty:`, and year letters when a tuned citation hides the author.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge.with(empty: "a")
#set bibliography(style: path("/tests/styles/" + sys.inputs.at("style", default: "apsa") + ".csl"))

empty: @doe99[] | plain: @doe99 | page: @doe99[p. 3]

hidden authors: @twin1[#tune(hide: "author") p. 3] @twin2[#tune(hide: "author") p. 3] | @twin1[only: 3] | @twin1 @twin2

#[
  #show: citeforge.with(empty: "y", bare: "in-text")
  year: @doe99[] | bare: @doe99
]

#bibliography(path("/tests/refs.bib"))
