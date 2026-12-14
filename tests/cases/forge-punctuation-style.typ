// The style's own `punctuation-in-quote` wins over the language's rule.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge
#set bibliography(style: path("/tests/styles/punctuation-outside.csl"))

style says outside: @art[title], then @art[title].

#bibliography(path("/tests/refs.bib"))
