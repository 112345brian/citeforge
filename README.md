# citeforge

Cite to your own specification. Everything
[smooth-pandoc](https://github.com/112345brian/smooth-pandoc) does (Pandoc's citation features in
`@key[...]` and `#cite`), plus control over each part of a citation, formats
written in Typst, and short forms for prose, possessive and other citations. Needs Typst 0.15.

```typ no-run
#import "@preview/citeforge:0.1.0": *
#show: citeforge                        // instead of smooth-pandoc
#set bibliography(style: path("apsa.csl"))

@doe99[only: 3]                         // (3)
@doe99['s p. 3]                         // Doe’s (1999, 3)
@doe99[#tune(hide: "year") p. 3]        // (Doe, 3)

#bibliography(path("refs.bib"))
```

## Install

citeforge is not on Typst Universe yet. Clone it and
[smooth-pandoc](https://github.com/112345brian/smooth-pandoc), which it needs,
to these folders, where `{data-dir}` is `~/Library/Application Support` on
macOS, `~/.local/share` on Linux and `%APPDATA%` on Windows:

- `{data-dir}/typst/packages/preview/smooth-pandoc/0.1.0`
- `{data-dir}/typst/packages/preview/citeforge/0.1.0`

## Options

Set them on the setup line, as in `#show: citeforge.with(titles: "plain")`.

| Option | Accepts | Default | Example |
| --- | --- | --- | --- |
| `labels` | More spellings for locator labels, each mapped to a CSL term such as `"page"`, `"chapter"` or `"section"` | `(:)` | `labels: ("S.": "page")` makes `@a[S. 3]` a page |
| `forms` | Your own prefixes, each a function `(key, text) => content` | `(:)` | `forms: (see: (key, text) => [(see #cite(key, form: "author"), #text)])` |
| `genitives` | Possessive rules by language code, each a function `name => content` | `(:)`, which keeps the built-in rules | `genitives: (fr: name => [de #name])` |
| `titles` | `auto`, `"italic"`, `"quotes"` or `"plain"` | `auto`: italic for whole works, quoted otherwise | `titles: "plain"` |
| `bare` | `"parenthetical"` or `"in-text"` | `"parenthetical"`: `@a` prints (Doe 1999) | `bare: "in-text"` makes `@a` print Doe (1999), as Pandoc does; `@a[]` is then (Doe 1999) |
| `empty` | `none`, a form name such as `"a"`, `"y"`, `"p"`, `"ps"` or `"b"` (not `"only"`), or one of your `forms` | `none`: `@a[]` is the plain citation | `empty: "a"` makes `@a[]` print Doe |

## Forms

Each has a spelled-out name and a short one. The colon is only needed when text
follows without a comma: `@a[y]`, `@a[s]`, `@a[p, p. 3]`. `only:` always
needs it.

| Spelled out | Short | APSA output |
| --- | --- | --- |
| `@a[prose: p. 3]` | `@a[p: p. 3]` | Doe (1999, 3) |
| `@a['s p. 3]` or `@a[possessive: p. 3]` | `@a[ps: p. 3]` | Doe’s (1999, 3) |
| `@a[possessive-author]` | `@a[s]` (or `@a[as]`) | Doe’s |
| `@a[author]` | `@a[a]` or `@a[-]` | Doe |
| `@a[year]` | `@a[y]` | 1999 |
| `@a[bare: p. 3]` | `@a[b: p. 3]` | Doe 1999, 3 |
| `@a[only: 319-320]` | `@a[=@, p. 319-320]` | (319–20) |

The space after the colon is optional. `@a[-]` prints the author alone. It is not Pandoc's `-@`, which does the
reverse: `@a[-@]` drops the author and prints (1999).

`'s` goes first inside the brackets:
`@a['s]`. It cannot go after the key (`@a's`), because a citation cannot see
the text that follows it. Brackets that start with one of these names and a
colon or comma, or hold only the name, are read as that form. To cite a locator
spelled like one, use braces: `@a[{a}]`.

Possessives follow the document language: English, German, Dutch, Norwegian,
Danish, Faroese and Swedish rules are built in, and `genitives:` adds others.

`only:` (locator only) applies to author-date styles. A numeric style keeps
its number, a note style treats it as `-@`, and a style that prints no locators
ignores it.

`^` capitalizes the name's first letter, for the start of a sentence:
`@a[^a]`, `@a[^p, p. 3]`, `@a[^s]`, `@a[^-]`, `@a[^'s]`. It changes nothing
when the style prints no lowercase start (APSA and APA print `van Dijk` as
`Dijk`; IEEE starts with the initial). Not available for `bare:`.

## Free text

Put quotes around anything you want printed exactly as typed.

| Write | APSA output |
| --- | --- |
| `@a["p. 3, 4, and 8, but not 5"]` | (Doe 1999, p. 3, 4, and 8, but not 5) |
| `@a[p: "p. 3, but not 5"]` | Doe (1999, p. 3, but not 5) |

Without quotes, the style formats the page numbers and keeps what follows
them: `@a[3, 4, and 8, but not 5]`. To print quotation marks themselves, put
`{}` first: `@a[{}, "the original position"]`.

## Titles and other fields

A bracket holding only a field name prints that value on its own.

| Write | Prints |
| --- | --- |
| `@a[title]` | the full title |
| `@a[short-title]` (or `shorttitle`) | the `shorttitle` field, else the full title |
| `@a[journal]` / `@a[booktitle]` | the journal or book it appears in |
| `@a[publisher]`, `@a[address]`, `@a[edition]`, `@a[series]` | |
| `@a[volume]`, `@a[number]`, `@a[chapter]`, `@a[page-range]` | |
| `@a[editor]`, `@a[translator]` | names |
| `@a[doi]`, `@a[url]`, `@a[isbn]`, `@a[issn]` | |
| `@a[note]`, `@a[abstract]` | |

`institution`, `school`, `organization`, `location`, `journaltitle` and `issue`
work too. A value the entry lacks prints as `[no journal]`, so it cannot go
missing unnoticed. `@a[page-range]` is the entry's own page range; `@a[only: 3]` (with
a colon) is a locator-only citation.

Titles are italic for books, reports, theses, films, songs, manuscripts and web
pages, and quoted otherwise. To
choose one look for the whole document:

```typ no-run
#show: citeforge.with(titles: "italic")     // or "quotes", "plain"
```

This needs a CSL file or `custom-style`. Only values Typst passes on to CSL can
be printed: your own made-up BibTeX fields cannot.

## Control over one citation: `#tune`

Put `#tune(...)` inside the brackets. Your CSL file still does the formatting.

| Setting | Values | APSA example |
| --- | --- | --- |
| `hide:` | `"author"`, `"year"`, `"title"`, `"locator"`, or several | `hide: ("author", "year")` → (3) |
| `add:` | `"author"`, `"year"`, `"title"` | `add: "title"` → (Smith et al. 2004, 3, “Flies”) |
| `names:` | `form`, `et-al-min`, `et-al-use-first`, `initials`, `and-word` | `names: (et-al-min: 10)` → (Smith, Jones, Brown, and Lee 2004) |
| `brackets:` | a pair, or `none` | `brackets: ("[", "]")` |
| `between:` | separator between works | `between: " / "` |
| `format:` | your own layout for this citation | `format: (part.year(), " — ", part.author())` |

`brackets` and `between` apply to the whole citation, the others to the work
they are written in:

```typ no-run
@doe99[see @, p. 3; @smith04[#tune(hide: "year") p. 4]]
#cite(<doe99>, supplement: tune(hide: "year"))
```

A tuned citation does not merge with its neighbours, so put grouped works in
one set of brackets.

## Your own format, no CSL file

`custom-style` turns a description into a style in memory.

```typ no-run
#set bibliography(style: custom-style(
  cite: (part.author(smallcaps: true), " ", part.year(), " | ", part.locator()),
  brackets: ("⟨", "⟩"),
  between: " + ",
))
```

`cite:` and `entry:` (the bibliography line) are lists of parts and strings. A
string between two parts prints only when both do.

| Part | Options |
| --- | --- |
| `part.author()` | `form`, `et-al-min`, `et-al-use-first`, `and-word`, `initials` |
| `part.year()` | |
| `part.title()` | `short` |
| `part.locator()` | `label:` `auto` (pages bare), `"always"`, `none`; `label-form` |
| `part.number()` | the citation number, for `numeric: true` |
| `part.field("publisher")` | any CSL variable |

Every part also takes `italic`, `bold`, `smallcaps`, `quotes`, `before` and
`after`. `custom-style` also takes `numeric`, `note`, `superscript` and
`page-ranges` (`"chicago"`, `"expanded"`, `"minimal"`, `"minimal-two"`).

## Your own prefixes

```typ no-run
#show: citeforge.with(forms: (
  see: (key, text) => [(see #cite(key, form: "author"), #text)],
))

@doe99[see:chapter two]
```

## Coming from citesugar

Replace `#show cite: citesugar` with `#show: citeforge`, and drop the citesugar
import. The `p:`, `ps:`, `a:`, `as:`, `y:` and `b:` prefixes, `forms:`,
`genitives:`, `cite-bare`, `cite-genitive`, `cite-prose-genitive` and
`cite-author-genitive` keep their names. Differences:

- locators are formatted by the style instead of printed as typed;
- `b:` drops the style's brackets and nothing else, so a numeric style whose
  brackets are not on the layout (IEEE) keeps them;
- in Swedish, a name ending in s, z or x takes no apostrophe;
- an unknown prefix is left as text.

## Credits

The short prefix syntax (`@key[p: ...]`), custom `forms:`, the language-aware
possessives and the `cite-genitive` / `cite-bare` names were inspired by
[citesugar](https://typst.app/universe/package/citesugar/) by Arkady Shaldov.
citeforge is written independently and does not depend on it.

## Empty brackets

`empty:` sets what `@key[]` prints.

```typ no-run
#show: citeforge.with(empty: "a")
@doe99[] wrote it @doe99[p. 3].   // the name, then an ordinary citation
```

It takes a form name (`"a"`, `"y"`, `"p"`, `"ps"`, `"b"`) or one of your
`forms:`. Without it, `@key[]` is the plain citation.

## Limits

- A title, field or year on its own counts as a citation, so in a note style it
  takes the place of the work's first full note.
- `a`, `y` and `s` print only a name or year and reject other text.
- Typst does not pass a conference paper's `organization` to styles, so
  `@x[organization]` prints "[no organization]" for `@inproceedings`.
- Everything in smooth-pandoc's limits applies.
- `hide`, `add`, `names`, `brackets`, `format`, `[title]` and other fields,
  `'s`, `ps:`, `b:`, `only:` and `^p` need a CSL file or `custom-style`, not a
  built-in style name.
- A numeric style shows a number, so hiding author or year changes nothing.
- `add:` can repeat something a style already prints (Chicago notes already
  has the title). Added authors and years use a plain format; an added title
  uses the style's own title macro when it has one.
- A list of parts cannot express different layouts by entry type. Write a CSL
  file for that.
- In a numeric `custom-style`, Typst builds `@a[prose:]`'s name from the
  bibliography entry, so punctuation you put right after the author shows up.

## Layout

Dependencies point inward.

| Folder | Holds | May use |
| --- | --- | --- |
| `src/rules/` | what a bracket means, what settings do to a work, name endings | only itself |
| `src/typst/` | reading markup, rendering, the plug into smooth-pandoc | rules, csl |
| `src/csl/` | building and changing CSL styles | smooth-pandoc's style module |

`lib.typ` only wires them. The tests fail if `src/rules/` reaches outward.

## Tests

```bash
sh tests/run.sh
```

It expects [smooth-pandoc](https://github.com/112345brian/smooth-pandoc) checked
out next to this repository, or set `SMOOTH_PANDOC`.
