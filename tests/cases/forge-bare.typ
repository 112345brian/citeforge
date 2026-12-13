// `bare: "in-text"`: a bare `@key` reads as it does in Pandoc.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge.with(bare: "in-text")
#set bibliography(style: path("/tests/styles/" + sys.inputs.at("style", default: "apsa") + ".csl"))
#set heading(numbering: "1.")

= Heading <sec>

bare: @doe99 | two: @doe99 @smith2004 | empty: @doe99[] | group: @doe99[; @smith2004]

unchanged: @doe99[p. 3] | @doe99[p:p. 3] | @doe99[-@] | #cite(<doe99>) | @doe99[y] | @sec | @fig

#figure([x], caption: [c]) <fig>

#bibliography(path("/tests/refs.bib"))
