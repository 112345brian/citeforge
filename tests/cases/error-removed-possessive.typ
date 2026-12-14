// expect: `['s]` was removed; write `[ps]`
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
@doe99['s p. 3]
#bibliography(path("/tests/refs.bib"))
