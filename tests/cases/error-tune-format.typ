// expect: unknown setting `format`
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
@doe99[#tune(format: ("x",)) p. 3]
#bibliography(path("/tests/refs.bib"))
