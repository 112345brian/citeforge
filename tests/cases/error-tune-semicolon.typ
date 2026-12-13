// expect: put a space before `;`
#import "@preview/citeforge:0.1.0": *
#show: citeforge
#set bibliography(style: path("/tests/styles/apsa.csl"))
@doe99[#tune(hide: "year"); @smith2004]
#bibliography(path("/tests/refs.bib"))
