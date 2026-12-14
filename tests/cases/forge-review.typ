// Regressions found in review.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge.with(
  forms: (see: (key, text) => [(see #cite(key, form: "author"), #text)]),
  genitives: (fr: name => [de #name]),
)
#set bibliography(style: path("/tests/styles/" + sys.inputs.at("style", default: "apsa") + ".csl"))

quoted: @doe99[p, "but not 5"] | @doe99["compare @ with this"] | @doe99["one; see @smith2004 two"] | @doe99[nope: "as quoted"] | @doe99[see: "p. 3"]

tune first: @doe99[#tune(hide: "year") p, p. 3] | @doe99[#tune(hide: "year") ps] | @doe99[#tune(hide: "year") a] | @doe99[#tune(hide: "year") "p. 3 only"] | @doe99[#tune(hide: "year") ; @smith2004]

tune add: @doe99[#tune(add: "title") p. 3] | no year: @doe99[p: #tune(hide: "year")]

fields: @th[school] | @th[title] | @tech[institution] | @tech[number] | @man[organization] | @man[title] | @proc[organization]

whole name: @dijk99[ps] | @smith2004[s] | @hooks00[^a]

#set text(lang: "nb")
norwegian: @doe99[s]

#set text(lang: "de")
german: @smith2004[^a] | @dijk99[s]

#set text(lang: "fr")
own rule: @doe99[ps] | #cite-genitive(<doe99>)

#bibliography(path("/tests/refs.bib"))
