// `@a[title]`, `@a[publisher]`: one value from the entry, on its own.
//
// Typst does not hand a package the bibliography's fields, so this goes through
// CSL: the document's style with its citation layout swapped for that value.
// Only what Typst passes on to CSL can be printed.

#import "@preview/smooth-pandoc:0.1.0": csl

#let element = csl.element

// BibTeX name (or CSL's own) to CSL variable.
#let variables = (
  publisher: "publisher", institution: "publisher", school: "publisher",
  organization: "publisher",
  address: "publisher-place", location: "publisher-place",
  journal: "container-title", journaltitle: "container-title",
  booktitle: "container-title",
  series: "collection-title",
  volume: "volume", number: "issue", issue: "issue", edition: "edition",
  chapter: "chapter-number", "page-range": "page",
  doi: "DOI", url: "URL", isbn: "ISBN", issn: "ISSN",
  note: "note", abstract: "abstract",
)

#let people = ("editor", "translator")

#let titles = ("title", "short-title", "shorttitle", "title-short")

#let names = titles + people + variables.keys()

// `look` is "italic", "quotes", "plain", or auto: italics for whole works and
// quotes for parts of one, as running text is usually written. The style's own
// title macros are not used, since they are written for the reference list.
#let title-parts(short, look) = {
  let attrs = (variable: "title")
  if short { attrs.insert("form", "short") }
  let shown(how) = element(
    "text",
    attrs: attrs + (italic: ("font-style": "italic"), quotes: (quotes: "true"), plain: (:)).at(how),
  )
  if look != auto { return shown(look) }
  element("choose", children: (
    element(
      "if",
      attrs: (type: "book report thesis motion_picture song manuscript webpage", match: "any"),
      children: (shown("italic"),),
    ),
    element("else", children: (shown("quotes"),)),
  ))
}

#let wanted-node(name, look) = {
  if name in titles { return title-parts(name != "title", look) }
  let variable = if name in people { name } else { variables.at(name) }
  let shown = if name in people {
    element("names", attrs: (variable: variable), children: (
      element("name", attrs: ("and": "text", delimiter: ", ")),
    ))
  } else {
    element("text", attrs: (variable: variable))
  }
  // Say so rather than print nothing when the entry has no such value.
  element("choose", children: (
    element("if", attrs: (variable: variable), children: (shown,)),
    element("else", children: (element("text", attrs: (value: "[no " + name + "]")),)),
  ))
}

/// A style whose citations print only `name`, in running text.
#let field-style(source, name, titles: auto) = {
  let root = csl.load-style(source)
  assert(
    root != none,
    message: "citeforge: @key[" + name + "] needs the CSL file. Use `path(\"your-style.csl\")` or `custom-style(..)`.",
  )
  let citation = element("citation", children: (
    element("layout", attrs: (delimiter: "; "), children: (wanted-node(name, titles),)),
  ))
  let children = root.children.map(c => {
    if type(c) == dictionary and c.tag == "citation" { citation } else { c }
  })
  // "in-text" keeps a note style from making a footnote of it.
  let style = element("style", attrs: root.attrs + (class: "in-text"), children: children)
  bytes(csl.serialize(style) + csl.derived-mark)
}
