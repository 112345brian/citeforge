// `@a[title]`, `@a[publisher]`: one value from the entry, on its own.
//
// Typst does not hand a package the bibliography's fields, so this goes through
// CSL: the document's style with its citation layout swapped for that value.
// Only what Typst passes on to CSL can be printed.

#import "@preview/smooth-pandoc:0.1.0": csl

#let element = csl.element

// BibTeX name (or CSL's own) to CSL variables, tried in order. Typst passes a
// school, institution or organization as `authority`.
#let variables = (
  publisher: ("publisher", "authority"), institution: ("authority", "publisher"),
  school: ("authority", "publisher"), organization: ("authority", "publisher"),
  address: "publisher-place", location: "publisher-place",
  journal: "container-title", journaltitle: "container-title",
  booktitle: "container-title",
  series: "collection-title",
  volume: "volume", number: ("number", "issue"), issue: ("issue", "number"), edition: "edition",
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
  let chain = if name in people { (name,) } else { variables.at(name) }
  if type(chain) == str { chain = (chain,) }
  let shown(variable) = if name in people {
    element("names", attrs: (variable: variable), children: (
      element("name", attrs: ("and": "text", delimiter: ", ")),
    ))
  } else {
    element("text", attrs: (variable: variable))
  }
  // Say so rather than print nothing when the entry has no such value.
  let branches = chain.enumerate().map(((i, variable)) => element(
    if i == 0 { "if" } else { "else-if" },
    attrs: (variable: variable),
    children: (shown(variable),),
  ))
  branches.push(element("else", children: (element("text", attrs: (value: "[no " + name + "]")),)))
  element("choose", children: branches)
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
