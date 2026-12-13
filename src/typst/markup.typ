// Typst markup in, citation shorthand out. The only module that knows how the
// shorthands arrive as content.

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: csl, syntax
#import "../rules/forms.typ": interpret, prefixes
#import "../csl/fields.typ": field-style, names as field-names

#let is-quote(node) = node.func() == smartquote and not node.at("double", default: true)

// Typst reads a leading `'` as a smartquote and a lone `-` as an empty list
// item. Both are turned back into the characters typed.
#let parts-of(supplement) = {
  let parts = if supplement.has("children") { supplement.children } else { (supplement,) }
  parts.filter(p => not (p.has("text") and p.text == ""))
}

#let is-option(node) = (
  node.func() == metadata
    and type(node.value) == dictionary
    and node.value.at("kind", default: none) == "smooth-pandoc-option"
)

#let is-space(node) = repr(node.func()) == "space"

// `#tune(..)` may come before a shorthand. It is set aside while the shorthand
// is read and put back afterwards.
#let split-options(supplement) = {
  let parts = parts-of(supplement)
  // `#tune(..);` leaves no `;` behind: Typst reads it as the end of the code,
  // and the next work would be left as a stray reference.
  let after-option = false
  for part in parts {
    assert(
      not (after-option and part.func() == ref),
      message: "citeforge: put a space before `;` after #tune(..): Typst reads `);` as the end of the code",
    )
    if not is-space(part) { after-option = is-option(part) }
  }
  let options = parts.filter(is-option)
  let rest = parts.filter(p => not is-option(p))
  if options.len() > 0 {
    while rest.len() > 0 and is-space(rest.first()) { rest = rest.slice(1) }
  }
  (options, rest.join())
}

#let as-typed(supplement) = {
  if supplement == none { return [] }
  let parts = parts-of(supplement)
  if parts.len() == 1 and parts.first().func() == list.item and parts.first().body in ([], [ ]) {
    return [#"-"]
  }
  let at = if parts.len() > 0 and parts.first().has("text") and parts.first().text == "^" { 1 } else { 0 }
  if parts.len() <= at or not is-quote(parts.at(at)) { return supplement }
  parts.at(at) = [#"'"]
  parts.join()
}

// The form written before quoted text: "" for none, or none when what is
// there is not a form.
#let form-before(before, own) = {
  let (text, _) = syntax.flatten(as-typed(before), ())
  let text = text.trim()
  if text == "" { return "" }
  let found = text.match(regex("^(\\^?)\\s*([\\p{L}-]+)\\s*[:,]$"))
  if found != none {
    let (cap, name) = found.captures
    if name in own and cap == "" { return name }
    if name in prefixes and name != "only" { return if cap == "" { name } else { "cap-" + name } }
  }
  let meant = interpret(text, own: own)
  if meant != none and meant.kind != "field" and meant.rest == "" { meant.name }
}

// `@a["p. 3, but not 5"]`, or `@a[p: "..."]`: quoted text prints as typed.
// Returns the form and the quoted content, or none.
#let quoted(supplement, own) = {
  if supplement == none { return none }
  let parts = parts-of(supplement)
  let marks = parts.enumerate().filter(p => (
    p.last().func() == smartquote and p.last().at("double", default: true)
  )).map(p => p.first())
  if marks.len() != 2 or marks.last() != parts.len() - 1 { return none }
  let before = parts.slice(0, marks.first()).join()
  let form = if before == none { "" } else { form-before(before, own) }
  if form == none { return none }
  let inside = parts.slice(marks.first() + 1, marks.last()).join()
  // `context` keeps the text whole: the citation reader cannot look inside it,
  // so `;` and `@` in it stay as typed.
  (form: form, inside: [#context inside])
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
  let (options, bare) = split-options(supplement)
  let opts = options.join()
  let again(body) = cite(it.key, form: it.form, style: it.at("style", default: auto), supplement: body)

  let verbatim = quoted(bare, forms.keys())
  if verbatim != none {
    let (form, inside) = verbatim
    if form in forms { return (forms.at(form))(it.key, [#opts#inside]) }
    // `{}` ends the locator before it starts, so the rest is free text.
    let prefix = if form != "" { form + ":" }
    return again([#opts#prefix#"{}, "#inside])
  }
  let (text, atoms) = syntax.flatten(as-typed(bare), ())
  let meant = interpret(text, own: forms.keys(), fields: field-names)
  if meant == none { return it }
  if meant.kind == "field" { return field-citation(it, meant.name, titles) }

  let rest = syntax.restore(meant.rest.trim(), atoms)
  if type(rest) == str { rest = [#rest] }
  if meant.kind == "own" { return (forms.at(meant.name))(it.key, [#opts#rest]) }
  // Rewrite to the colon spelling, which the citation rule reads.
  again([#opts#(meant.name):#rest])
}
