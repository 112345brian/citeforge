// Per-citation control on top of the document's CSL style.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge
#set bibliography(style: path("/tests/styles/" + sys.inputs.at("style", default: "apsa") + ".csl"))

base: @smith2004[p. 3]

hide year: @smith2004[#tune(hide: "year") p. 3]

hide author: @smith2004[#tune(hide: "author") p. 3]

hide locator: @smith2004[#tune(hide: "locator") p. 3]

hide author, year: @smith2004[#tune(hide: ("author", "year")) p. 3]

add title: @smith2004[#tune(add: "title") p. 3]

all names: @smith2004[#tune(names: (et-al-min: 10, et-al-use-first: 10))]

long names: @smith2004[#tune(names: (form: "long", et-al-min: 10, et-al-use-first: 10, initials: false, and-word: "symbol"))]

fewer names: @smith2004[#tune(names: (et-al-min: 2, et-al-use-first: 1))]

brackets: @smith2004[#tune(brackets: ("[", "]")) p. 3] | @smith2004[#tune(brackets: none) p. 3]

between: @doe99[#tune(between: " / ") p. 3; @smith2004]

own format: @smith2004[#tune(format: (part.year(), " — ", part.author(), ", ", part.locator(label: "always"))) p. 3]

mixed works: @doe99[see @, p. 3; @smith2004[#tune(hide: "year") p. 4]]

in text: @smith2004[#tune(names: (et-al-min: 10, et-al-use-first: 10))p:p. 3]

through cite: #cite(<doe99>, supplement: tune(hide: "year"))

neighbours: @doe99 @smith2004[#tune(hide: "year")] @doe99

function form: #pc-items(item(<doe99>, locator: 3, tune: tune(hide: "year")))

#bibliography(path("/tests/refs.bib"))
