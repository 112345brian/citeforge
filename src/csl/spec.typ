// Write a citation format in Typst. It becomes a CSL style in memory, so it
// works with everything that works on a CSL file.

#import "@preview/smooth-pandoc:0.1.0": csl

/// The pieces of a `custom-style` or `tune(format: ..)` list: `part.author()`,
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

#let default-entry = (
  part.author(form: "long", et-al-min: 20, et-al-use-first: 19),
  part.year(before: " (", after: ")"),
  ". ",
  part.title(short: false),
  ". ",
  part.field("container-title", italic: true),
  " ",
  part.field("volume"),
  ": ",
  part.field("page"),
  ".",
)

/// A complete style from your own description, as the bytes `cite` and
/// `bibliography` accept. No CSL file involved.
///
/// ```typ
/// #set bibliography(style: custom-style(
///   cite: (part.author(), " ", part.year(), ", ", part.locator()),
/// ))
/// ```
#let custom-style(
  cite: (part.author(), " ", part.year(), ", ", part.locator()),
  brackets: ("(", ")"),
  between: "; ",
  entry: default-entry,
  numeric: false,
  note: false,
  superscript: false,
  page-ranges: none,
) = {
  let layout-attrs = (delimiter: between)
  if brackets != none {
    layout-attrs.insert("prefix", brackets.at(0))
    layout-attrs.insert("suffix", brackets.at(1))
  }
  if superscript { layout-attrs.insert("vertical-align", "sup") }

  let key(macro) = element("key", attrs: (macro: macro))
  let sort = element("sort", children: if numeric {
    (element("key", attrs: (variable: "citation-number")),)
  } else {
    (key("sort-author"), key("sort-year"))
  })
  // Closing punctuation belongs to the layout: left on a group, it leaks into
  // the author-only form Typst builds from the entry.
  let close = (:)
  if type(entry.last()) == str {
    close.insert("suffix", entry.last())
    entry = entry.slice(0, -1)
  }
  let entry-layout = (compile(entry),)
  if numeric {
    entry-layout = (element("text", attrs: (variable: "citation-number", prefix: "[", suffix: "] ")),) + entry-layout
  }

  let text-node(tag, value) = element(tag, children: (value,))
  let info = element("info", children: (
    text-node("title", "citeforge custom style"),
    text-node("id", "urn:citeforge:custom"),
    element("category", attrs: (citation-format: if numeric { "numeric" } else if note { "note" } else { "author-date" })),
    text-node("updated", "2026-01-01T00:00:00+00:00"),
  ))
  let root = element(
    "style",
    attrs: (
      version: "1.0",
      class: if note { "note" } else { "in-text" },
    ) + if page-ranges != none { (page-range-format: page-ranges) },
    children: (
      info,
      element("macro", attrs: (name: "sort-author"), children: (node-of(part.author(form: "long")),)),
      element("macro", attrs: (name: "sort-year"), children: (node-of(part.year()),)),
      element("citation", attrs: (disambiguate-add-year-suffix: "true"), children: (
        sort,
        element("layout", attrs: layout-attrs, children: (compile(cite),)),
      )),
      element("bibliography", attrs: (hanging-indent: if numeric { "false" } else { "true" }), children: (
        ..if not numeric { (sort,) },
        element("layout", attrs: close, children: entry-layout),
      )),
    ),
  )
  bytes(csl.serialize(root))
}
