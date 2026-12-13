#import "@preview/citeforge:0.1.0": *
#set page(width: 30cm, height: auto)
#show: citeforge
#let style = sys.inputs.at("style", default: "apsa")
#set bibliography(style: path("/tests/styles/" + style + ".csl"))

A #pc[see @smith2004, p. 319-320 and _passim_; also @doe99, chap. 1].

B #pct[@doe99 [p. 319-320]] says. C #pc[-@smith2004, pp. 1234-1239]. D #pct[@smith2004] says.

E #pc[@doe99; @smith2004]. F #pc[@smith2004, p. 101-108; @doe99{ii, A}, x]. G #pc[@doe99, sec. 3; @doe99b, 4-6, 9]

H.#footnote[Explicit #pc[@doe99, p. 3] and #pct[@doe99 [p. 4]] here.]

I #pc[=@smith2004, p. 319-320] J #pc-possessive[@doe99, p. 3] K #pc-bare[@doe99, p. 3] L #pc("[@{https://ex.com/b?n=1&d=2}, p. 2]") M #pc("@DBLP:books/x-1 [p. 2; also @{Foo_bar.baz.}]") N #pc[@DBLP:books/x-1, p. 7]

O #pc-year("doe99") P #pc-author[@doe99] Q #pc-items(item("doe99", prefix: [cf.], locator: 12, suffix: [emphasis added]), "smith2004") R #pc[@doe99{}, 99 years later] S #pc[@doe99] @smith2004 T @doe99 #pc[-@smith2004]
#nocite[@doe99b]

#bibliography(path("/tests/refs.bib"))
