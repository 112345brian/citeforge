// expect: `[-]` was removed; write `[a]`
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
@doe99[-]
#bibliography(path("/tests/refs.bib"))
