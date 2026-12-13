// Short forms, spelled-out forms, function forms and your own prefixes.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge.with(forms: (
  x: (key, text) => [(see the whole of #cite(key, form: "author"), #text)],
  b: (key, text) => [custom b],
))
#set bibliography(style: path("/tests/styles/" + sys.inputs.at("style", default: "apsa") + ".csl"))

prefixes: @doe99[p:] | @doe99[p:p. 64] | @doe99[ps:] | @doe99[as:] | @doe99[a:] | @doe99[y:] | @lewis86[ps:] | @lewis86[as:] | @smith2004[as:]

custom: @doe99[x:chapter two] | @doe99[b:]

spelled out: @doe99[prose: p. 3] | @doe99[possessive: p. 3] | @doe99[possessive-author:] | @doe99[author:] | @doe99[year:] | @doe99[bare: p. 3] | @doe99[only: 319-320]

no colon: @doe99[s] | @doe99[y] | @doe99[a] | @doe99[p] | @doe99[p, p. 3] | @doe99[ps] | @doe99[b, p. 3] | @doe99[author] | @doe99[year] | @doe99[x]

dash: @doe99[-] | #cite(<doe99>, supplement: "-") | suppressed: @doe99[-@] | @doe99[-@, p. 3]

capital: @dijk99[^p] | @dijk99[^p, p. 3] | @dijk99[^prose: p. 3] | @dijk99[^s] | @dijk99[^a] | @dijk99[^-] | @dijk99[^'s] | @dijk99[^ps] | @dijk99[^possessive: p. 3] | @hooks00[^a] | @hooks00[^p] | @doe99[^p]

lowercase: @dijk99[p] | @dijk99[s] | @dijk99[a] | @dijk99['s] | @dijk99 | @hooks00[a]

untouched by it: @doe99[^] | @doe99[^y]

titles: @art[title] | @art[short-title] | @art[shorttitle] | @doe99[title] | @dijk99[title]

fields: @art[journal] | @art[volume] | @art[number] | @art[page-range] | @art[doi] | @art[url] | @art[abstract] | @art[note]

more: @art[publisher] | @art[address] | @art[edition] | @art[series] | @art[isbn] | @art[issn] | @art[editor] | @art[translator] | @art[booktitle] | @art[school]

missing and neighbours: @doe99[journal] | @art[title] @doe99

quoted: @doe99["p. 3, 4, and 8, but not 5"] | @doe99[p: "p. 3, but not 5"] | @doe99["see the appendix"] | @doe99[^p: "throughout"]

quotes kept: @doe99[{}, "the original position"] | @doe99[see "x"] | @doe99["a" and "b"] | @doe99[{}, _all_ of it] | @doe99["_all_ of it"]

not forms: @doe99[{a}] | @doe99[passim] | @doe99[sic] | @doe99[pages 3]

apostrophe: @doe99['s] | @doe99['s p. 3] | @doe99['s, p. 3] | @doe99[’s] | @lewis86['s] | #cite(<doe99>, supplement: "'s") | @doe99['see @'] | @doe99['s; also @smith2004]

functions: #cite-bare(<doe99>) | #cite-bare(<doe99>, supplement: [p. 64]) | #cite-genitive(<doe99>) | #cite-genitive(<lewis86>, form: "author") | #cite-prose-genitive(<doe99>, supplement: [p. 3]) | #cite-genitive(<lewis86>, genitives: (en: it => it + [’s]))

#set text(lang: "de")
german: @doe99[ps:] | @lewis86[as:] | #cite-genitive(<doe99>)

#set text(lang: "sv")
swedish: @doe99[as:] | @lewis86[as:]

#bibliography(path("/tests/refs.bib"))
