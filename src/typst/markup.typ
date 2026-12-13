// Typst markup in, citation shorthand out. The only module that knows how the
// shorthands arrive as content.

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: csl, syntax
#import "../rules/forms.typ": interpret
#import "../csl/fields.typ": field-style, names as field-names

#let is-quote(node) = node.func() == smartquote and not node.at("double", default: true)

// Typst reads a leading `'` as a smartquote and a lone `-` as an empty list
// item. Both are turned back into the characters typed.
#let as-typed(supplement) = {
  let parts = if supplement.has("children") { supplement.children } else { (supplement,) }
  let parts = parts.filter(p => not (p.has("text") and p.text == ""))
  if parts.len() == 1 and parts.first().func() == list.item and parts.first().body in ([], [ ]) {
    return [#"-"]
  }
  let at = if parts.len() > 0 and parts.first().has("text") and parts.first().text == "^" { 1 } else { 0 }
  if parts.len() <= at or not is-quote(parts.at(at)) { return supplement }
  parts.at(at) = [#"'"]
  parts.join()
}

// `@a["p. 3, but not 5"]`, or `@a[p: "..."]`: quoted text prints as typed.
// Returns the form written before the quotes and the quoted content, or none.
#let quoted(supplement) = {
  let parts = if supplement.has("children") { supplement.children } else { (supplement,) }
  let parts = parts.filter(p => not (p.has("text") and p.text == ""))
  let marks = parts.enumerate().filter(p => (
    p.last().func() == smartquote and p.last().at("double", default: true)
  )).map(p => p.first())
  if marks.len() != 2 or marks.last() != parts.len() - 1 { return none }
  let before = parts.slice(0, marks.first()).join()
  if before == none { before = [] }
  let (text, _) = syntax.flatten(before, ())
  if text.match(regex("^\\s*(\\^?[\\p{L}-]+:)?\\s*$")) == none { return none }
  (before: before, inside: parts.slice(marks.first() + 1, marks.last()).join())
}

// One value of an entry, printed in the running text.
#let field-citation(it, name, titles) = context {
  let source = it.at("style", default: auto)
  if source == auto { source = csl.active-style() }
  [#h(0pt)#cite(it.key, style: field-style(source, name, titles: titles))#h(0pt)]
}

/// `show cite:` rule for the shorthands. `forms` are the writer's own
/// prefixes: `forms.name(key, text)`, where `text` is what follows.
#let shorthand(it, forms: (:), titles: auto) = {
  let supplement = it.at("supplement", default: none)
  if supplement in (none, auto) { return it }
  let verbatim = quoted(supplement)
  if verbatim != none {
    // `{}` ends the locator before it starts, so the rest is free text.
    let body = [#verbatim.before#"{}, "#verbatim.inside]
    return cite(it.key, form: it.form, style: it.at("style", default: auto), supplement: body)
  }
  let (text, atoms) = syntax.flatten(as-typed(supplement), ())
  let meant = interpret(text, own: forms.keys(), fields: field-names)
  if meant == none { return it }
  if meant.kind == "field" { return field-citation(it, meant.name, titles) }

  let rest = syntax.restore(meant.rest.trim(), atoms)
  if type(rest) == str { rest = [#rest] }
  if meant.kind == "own" { return (forms.at(meant.name))(it.key, rest) }
  // Rewrite to the colon spelling, which the citation rule reads.
  cite(it.key, form: it.form, style: it.at("style", default: auto), supplement: [#(meant.name):#rest])
}
