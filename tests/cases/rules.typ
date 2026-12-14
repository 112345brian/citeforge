// The inner rules, tested without a document, a style or a citation.
#import "/src/rules/forms.typ": interpret, form-names, removed
#import "/src/rules/names.typ": endings, capitalized
#import "/src/rules/works.typ": settle

#let spell(name, rest: "") = (kind: "spell", name: name, rest: rest)
#let read(text) = interpret(text, own: ("x",), fields: ("title", "page-range", "year"))

// Removed spellings are not forms.
#for text in ("-", "'s", "’s, p. 3", "as", "as:", "^-", "^'s", "^as") {
  assert.eq(read(text), none)
  assert(removed(text) != none, message: text)
}
#assert.eq(removed("'s p. 3"), (old: "'s", new: "ps"))
#assert.eq(removed("^as, p. 3"), (old: "^as", new: "^s"))
// Ordinary text that only looks similar.
#for text in ("as cited in Lee", "assumed", "'sic'", "'see'", "-3", "- and more", "-@", "s", "ps", "a", "", "p: 's") {
  assert.eq(removed(text), none, message: text)
}
#assert.eq(removed("as:", own: ("as",)), none)
#assert.eq(read("ps, p. 3"), spell("ps", rest: "p. 3"))
#assert.eq(read("s"), spell("s"))
#assert(not form-names.contains("as") and not form-names.contains("cap-as"))
#assert.eq(read("y"), spell("y"))
#assert.eq(read("p, p. 3"), spell("p", rest: "p. 3"))
#assert.eq(read("p: p. 3"), none)
#assert.eq(read("^p"), spell("cap-p"))
#assert.eq(read("^a"), spell("cap-a"))
#assert.eq(read("^ps"), spell("cap-ps"))
#assert.eq(read("^"), none)
#assert.eq(read("^y"), none)
#assert.eq(read("x:two"), (kind: "own", name: "x", rest: "two"))
#assert.eq(read("title"), (kind: "field", name: "title"))
#assert.eq(read("page-range"), (kind: "field", name: "page-range"))
#assert.eq(read("only: 3"), none)
#assert.eq(read("only"), none)
#assert.eq(read("pages"), none)
#assert.eq(read("pages 3"), none)
#assert.eq(read("year"), spell("year"))
#assert.eq(read("passim"), none)
#assert.eq(read(""), none)
#assert("cap-a" in form-names and "p" not in form-names)

#assert.eq((endings.en)("Lewis"), "’")
#assert.eq((endings.en)("Doe"), "’s")
#assert.eq((endings.de)("al."), none)
#assert.eq((endings.sv)("Lewis"), "")
#assert.eq((endings.de)(""), none)
#assert.eq(capitalized("bell"), "Bell")
#assert.eq(capitalized("et"), "et")

#let work(..changes) = (
  (key: "a", locator: "3", raw: [3], locator-only: false, suppress-author: false, options: (:)) + changes.named()
)
#let never() = panic("the style was asked about without need")
#assert.eq(settle(work(), never), work())
#assert.eq(settle(work(options: (hide: ("author", "locator"))), never), work(suppress-author: true, locator: none, raw: none))
#let author-date() = (by-author: true, note: false)
#let numeric() = (by-author: false, note: false)
#let note() = (by-author: false, note: true)
#assert.eq(settle(work(locator-only: true), author-date), work(suppress-author: true, options: (hide: ("year", "title"))))
#assert.eq(settle(work(locator-only: true), numeric), work())
#assert.eq(settle(work(locator-only: true), note), work(suppress-author: true))
