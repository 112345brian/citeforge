// The document-wide choice of how titles look.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge.with(titles: sys.inputs.at("titles", default: "quotes"))
#set bibliography(style: path("/tests/styles/" + sys.inputs.at("style", default: "apsa") + ".csl"))

set: @art[title] | @art[short-title] | @doe99[title]

#bibliography(path("/tests/refs.bib"))
