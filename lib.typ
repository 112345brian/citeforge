// citeforge: everything in smooth-pandoc, plus control over each part of a
// citation and styles written in Typst. This file only wires the parts.
//
//   src/rules/  what citations mean; pure, imports nothing outward
//   src/typst/  markup, rendering and the plug into smooth-pandoc
//   src/csl/    building and changing CSL styles

#import "@preview/smooth-pandoc:0.1.0" as core
#import core: nocite
#import "src/typst/markup.typ": shorthand
#import "src/typst/extension.typ": extension-with
#import "src/typst/functions.typ": cite-bare, cite-genitive, cite-prose-genitive, cite-author-genitive, pc, pct, pc-bare, pc-possessive, pc-author, pc-year, item, pc-items, setup-genitives
#import "src/csl/tune.typ": tune
#import "src/csl/spec.typ": custom-style, part

/// Setup: `#show: citeforge`. Use it instead of `smooth-pandoc`.
///
/// - `labels`: extra locator spellings.
/// - `forms`: your own prefixes, e.g. `(x: (key, text) => ..)`.
/// - `genitives`: possessive rules by language, `(lang: name => ..)`.
/// - `titles`: how `@a[title]` looks: auto (italic for whole works, quoted
///   otherwise), "italic", "quotes" or "plain".
/// - `bare`: "in-text" makes a bare `@key` read as in Pandoc; see smooth-pandoc.
#let citeforge(labels: (:), forms: (:), genitives: (:), titles: auto, bare: "parenthetical", body) = {
  assert(
    titles in (auto, "italic", "quotes", "plain"),
    message: "citeforge: titles takes auto, \"italic\", \"quotes\" or \"plain\"",
  )
  core.smooth-pandoc(labels: labels, extension: extension-with(genitives), bare: bare, {
    // Declared here so that it runs before the built-in syntax.
    show cite: it => shorthand(it, forms: forms, titles: titles)
    setup-genitives.update(genitives)
    body
  })
}
