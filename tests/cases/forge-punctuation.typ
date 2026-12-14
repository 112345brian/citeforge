// A comma or period typed after a quoted title goes inside the quotes.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge.with(
  punctuation: if "punctuation" in sys.inputs { sys.inputs.punctuation } else { auto },
  forms: (mine: (key, text) => [own]),
)
#set bibliography(style: path("/tests/styles/" + sys.inputs.at("style", default: "apsa") + ".csl"))

comma: @art[title], then. period: @art[short-title]. end

italic: @doe99[title], and @doe99[title].

not after it: @art[title] , spaced | @art[title]; semi | @art[title]... dots | @art[title]

not a title: @art[journal], and @doe99, and @doe99[p. 3], and @art[mine], end

call: #cite(<art>, supplement: [title]), tuned: @art[#tune(hide: "year") title].

- item @art[title], here

#emph[in emphasis @art[title], here] and *strong @art[title].*

#quote[a quotation of @art[title].]

#include "/tests/punctuation-part.typ"

#[
  #set text(lang: "en", region: "GB")
  british: @art[title], and.
]

#bibliography(path("/tests/refs.bib"))
