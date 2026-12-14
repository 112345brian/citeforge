// expect: `[as]` was removed; write `[s]`
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
@doe99[as:]
#bibliography(path("/tests/refs.bib"))
