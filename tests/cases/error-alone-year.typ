// expect: prints only the name or year
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
@doe99[a: see; @smith2004, p. 4]
#bibliography(path("/tests/refs.bib"))
