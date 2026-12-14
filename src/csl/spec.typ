// Turns a list of `part`s and strings into CSL, for `tune(format: ..)`.

#import "@preview/smooth-pandoc:0.1.0": csl

/// The pieces of a `tune(format: ..)` list: `part.author()`,
/// `part.year()`, `part.title()`, `part.locator()`, `part.number()` and
/// `part.field("name")`. Each takes `italic`, `bold`, `smallcaps`, `quotes`,
/// `before` and `after`.
#import "parts.typ" as part

#let element = csl.element

#let node-of(piece) = {
  if type(piece) == function { piece = piece() }
  let look = piece.look
  let group(children) = element("group", attrs: look, children: children)
  if piece.kind == "author" {
    let name-attrs = (
      form: piece.form,
      delimiter: ", ",
      et-al-min: str(piece.et-al-min),
      et-al-use-first: str(piece.et-al-use-first),
    )
    if piece.and-word != none { name-attrs.insert("and", piece.and-word) }
    if piece.initials { name-attrs.insert("initialize-with", ". ") }
    let substitute = element("substitute", children: (
      element("names", attrs: (variable: "editor")),
      element("text", attrs: (variable: "title", form: "short")),
    ))
    group((element("names", attrs: (variable: "author"), children: (
      element("name", attrs: name-attrs),
      substitute,
    )),))
  } else if piece.kind == "year" {
    group((element("choose", children: (
      element("if", attrs: (variable: "issued"), children: (
        element("date", attrs: (variable: "issued", date-parts: "year", form: "text")),
      )),
      element("else", children: (element("text", attrs: (term: "no date", form: "short")),)),
    )),))
  } else if piece.kind == "title" {
    let attrs = (variable: "title")
    if piece.short { attrs.insert("form", "short") }
    group((element("text", attrs: attrs),))
  } else if piece.kind == "locator" {
    let value = element("text", attrs: (variable: "locator"))
    let labelled = element("label", attrs: (variable: "locator", form: piece.label-form, suffix: " "))
    if piece.label == none {
      group((value,))
    } else if piece.label == "always" {
      group((labelled, value))
    } else {
      group((element("choose", children: (
        element("if", attrs: (locator: "page")),
        element("else", children: (labelled,)),
      )), value))
    }
  } else if piece.kind == "number" {
    group((element("text", attrs: (variable: "citation-number")),))
  } else {
    group((element("text", attrs: (variable: piece.name)),))
  }
}

/// Turn a list of parts and literal strings into CSL. A string between two
/// parts is printed only when both sides are: each step nests a group whose
/// delimiter is that string.
#let compile(template) = {
  let done = none
  let pending = ""
  for piece in template {
    if type(piece) == str {
      pending += piece
      continue
    }
    let node = node-of(piece)
    if done == none {
      if pending != "" { node.attrs.insert("prefix", pending + node.attrs.at("prefix", default: "")) }
      done = node
    } else {
      let attrs = if pending == "" { (:) } else { (delimiter: pending) }
      done = element("group", attrs: attrs, children: (done, node))
    }
    pending = ""
  }
  assert(done != none, message: "citeforge: a format needs at least one part")
  if pending != "" { done = element("group", attrs: (suffix: pending), children: (done,)) }
  done
}
