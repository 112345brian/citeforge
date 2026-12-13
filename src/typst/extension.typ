// citeforge's plug into smooth-pandoc: applies the rules to the parsed works and
// hands the renderer styles and name decorations.

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: csl
#import "../rules/forms.typ": prefixes, form-names
#import "../rules/names.typ": endings, capitalized
#import "../rules/works.typ": settle, pick, item-settings, citation-settings
#import "../csl/tune.typ": transform

// The name rules work on text, so match it inside the rendered citation.
#let suffixing(ending) = name => {
  show regex("(?s).+"): it => {
    let added = ending(it.text.trim())
    if added == none { it } else { [#it#added] }
  }
  name
}

#let capital(name) = {
  show regex("^\\p{Ll}[\\p{L}’'-]*"): it => [#capitalized(it.text)]
  name
}

// The possessive for the document's language. Must be called in context.
#let possessive-of(genitives) = {
  let all = endings.pairs().map(p => (p.first(), suffixing(p.last()))).to-dict() + genitives
  all.at(text.lang, default: all.at("en"))
}

#let style-kind(source) = {
  let root = csl.load-style(source)
  assert(root != none, message: "citeforge: locator only needs the CSL file")
  csl.style-info(root)
}

// Called by the core with the parsed works before it renders them.
#let resolve(items, form, source, genitives: (:)) = {
  let items = items
  let wants-capital = type(form) == str and form.starts-with("cap-")
  if wants-capital { form = form.slice(4) }
  let form = prefixes.at(form, default: form)
  if form == "only" {
    items = items.map(item => item + (locator-only: true))
    form = "normal"
  }
  if form == "p" { form = "in-text" }
  if form == "a" or form == "y" {
    let kind = if form == "a" { "author" } else { "year" }
    let alone = cite(label(items.first().key), form: kind)
    if wants-capital { alone = capital(alone) }
    return (content: [#h(0pt)#alone#h(0pt)])
  }

  let items = items.map(item => settle(item, () => style-kind(source)))
  let changes = (:)
  for item in items { changes += pick(item.options, citation-settings) }
  let source = if changes.len() > 0 { transform(source, changes) } else { source }
  let items = items.map(item => {
    let own = pick(item.options, item-settings)
    if own.len() > 0 {
      item.insert("style", transform(source, own))
    } else if changes.len() > 0 {
      item.insert("style", source)
    }
    item.options = (:)
    item
  })

  let forms = (b: "bare", ps: "possessive", "as": "possessive-author")
  (
    items: items,
    source: source,
    form: forms.at(form, default: form),
    possessive: possessive-of(genitives),
    name: if wants-capital { capital },
  )
}

#let extension-with(genitives) = (forms: form-names, resolve: resolve.with(genitives: genitives))

#let extension = extension-with((:))
