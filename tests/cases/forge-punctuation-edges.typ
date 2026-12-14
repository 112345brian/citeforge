// Ways of writing a title citation that rebuilding it must not break.
#import "@preview/citeforge:0.1.0": *
#set page(width: 40cm, height: auto)
#show: citeforge
#set bibliography(style: path("/tests/styles/" + sys.inputs.at("style", default: "apsa") + ".csl"))
#set heading(numbering: "1.")

= On @art[title]. <sec>

see @sec, then.

own style: #cite(<art>, supplement: [title], style: path("/tests/styles/apsa.csl")), and #cite(<art>, supplement: [title], form: "prose").

ref: #ref(<art>, supplement: [title]), and @art[title].@doe99 next, @art[title],@doe99

+ numbered @art[title].

/ Term: described @art[title].

#footnote[In a note @art[title].]

#set text(size: 9pt)
after a set rule @art[title].

#bibliography(path("/tests/refs.bib"))
