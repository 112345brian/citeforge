// expect: needs one
#import "@preview/citeforge:0.1.0": *
#set cite(style: path("/tests/styles/apsa.csl"))
#pc[=@doe99]
#bibliography(path("/tests/refs.bib"))
