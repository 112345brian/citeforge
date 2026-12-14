// expect: `[as]` was removed
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
#cite(<doe99>, supplement: "as:")
#bibliography(path("/tests/refs.bib"))
