// The same citations as functions.

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: syntax
#import "../rules/forms.typ": form-names
#import "extension.typ": extension-with

// The `genitives:` given at setup, so that the functions follow it too.
#let setup-genitives = state("citeforge:genitives", (:))
#let current() = extension-with(setup-genitives.get())

// Function forms, under the names citesugar users know. They need no setup
// rule.
#let sugared(prefix, key, supplement, style, genitives: (:)) = context {
  let body = if supplement == none { [#prefix:] } else { [#prefix:#supplement] }
  let parsed = syntax.parse-supplement(str(key), body, forms: form-names + ("p",))
  core.render(parsed.items, form: parsed.form, source: style, extension: extension-with(setup-genitives.get() + genitives))
}

#let cite-bare(key, supplement: none, style: auto) = sugared("b", key, supplement, style)
#let cite-genitive(key, supplement: none, style: auto, form: "prose", genitives: (:)) = {
  assert(form in ("prose", "author"), message: "citeforge: cite-genitive takes form \"prose\" or \"author\"")
  sugared(if form == "prose" { "ps" } else { "as" }, key, supplement, style, genitives: genitives)
}
#let cite-prose-genitive = cite-genitive.with(form: "prose")
#let cite-author-genitive = cite-genitive.with(form: "author")

#let pc(input) = context core.run(input, extension: current())
#let pct(input) = context core.run(input, in-text: true, extension: current())
#let pc-bare(input) = context core.run(input, in-text: false, form: "b", extension: current())
#let pc-possessive(input) = context core.run(input, in-text: true, form: "ps", extension: current())

#let alone(key, form) = [#h(0pt)#cite(label(core.keys-of((key,)).first()), form: form)#h(0pt)]

/// The author name(s) alone, or the year alone.
#let pc-author(key) = alone(key, "author")
#let pc-year(key) = alone(key, "year")

/// Like `core.item`, plus `tune: tune(..)`.
#let item(key, tune: none, ..args) = {
  let work = core.item(key, ..args)
  if tune != none { work.options = tune.value.options }
  work
}

#let pc-items(..works, in-text: false) = context core.pc-items(
  ..works.pos().map(w => if type(w) == dictionary { w } else { item(w) }),
  in-text: in-text,
  extension: current(),
)
