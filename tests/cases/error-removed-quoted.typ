// expect: `['s]` was removed
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
@doe99['s "his own words"]
#bibliography(path("/tests/refs.bib"))
