// expect: `['s]` was removed
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
@doe99[#tune(hide: "year") 's]
#bibliography(path("/tests/refs.bib"))
