// Parts of a format, used as `part.author()`. Every part takes `italic`,
// `bold`, `smallcaps`, `quotes`, `before` and `after`; the last two vanish with
// the part.

#let formatting(italic: false, bold: false, smallcaps: false, quotes: false, before: none, after: none) = {
  let attrs = (:)
  if italic { attrs.insert("font-style", "italic") }
  if bold { attrs.insert("font-weight", "bold") }
  if smallcaps { attrs.insert("font-variant", "small-caps") }
  if quotes { attrs.insert("quotes", "true") }
  if before != none { attrs.insert("prefix", before) }
  if after != none { attrs.insert("suffix", after) }
  attrs
}

/// Author names. `form` is "short" or "long"; `and-word` is "text", "symbol"
/// or none; `initials: false` spells given names out.
#let author(form: "short", et-al-min: 3, et-al-use-first: 1, and-word: "text", initials: true, ..look) = (
  kind: "author",
  form: form,
  et-al-min: et-al-min,
  et-al-use-first: et-al-use-first,
  and-word: and-word,
  initials: initials,
  look: formatting(..look),
)

/// The year of publication.
#let year(..look) = (kind: "year", look: formatting(..look))

/// The title; the short title unless `short: false`.
#let title(short: true, ..look) = (kind: "title", short: short, look: formatting(..look))

/// The page or other locator. `label`: auto prints "chap." and the like but
/// leaves pages bare; "always" labels pages too; none prints only the value.
#let locator(label: auto, label-form: "short", ..look) = (
  kind: "locator",
  label: label,
  label-form: label-form,
  look: formatting(..look),
)

/// The citation number, for numeric styles.
#let number(..look) = (kind: "number", look: formatting(..look))

/// Any CSL variable: "publisher", "container-title", "volume", "page", "DOI".
#let field(name, ..look) = (kind: "field", name: name, look: formatting(..look))
