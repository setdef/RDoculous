# The folio theme

This page is for people who change the folio theme. [How RDoculous builds a site](building-a-site.md) says how a theme fits into a build; this page says how folio is put together, and why.

## The idea

Folio sets each page as a sheet of a standards manual. A running head across the top holds the project, the search, the versions, and the scheme toggle. A left margin holds the page's name and the index; the reading column holds the page; a right margin holds what helps the reader move through it. Folio sets the page in one ink on one paper, with rules that open each major block and part its entries, and uses one tint only to mark where the reader stands: the current version, page, and section. Folio sets a link in running text in a darker link color with a full underline, so the tint never has to mean "link".

A class page reads as a dictionary. Each member's Ruby notation, such as `::new`, `#brew`, or `::MAX_CAPACITY`, sits flush left in a gutter, and the member's signature and text follow it. The notation is Ruby's, so a reader who knows Ruby reads it without a legend.

## How the pieces fit

- **A project picks folio with `theme folio`.** `Themes::NAMED` maps each name the schema allows to a theme's class, the settings carry that class, and the project's `Style` pairs it with the project's style sheets, so every run and the front page render with folio.
- **`Theme::Folio` is a `Theme::Templated`, a `Theme` with its own templates.** It keeps everything Aliki's generator does: the pages it writes, the search index, the folder indexes and the main page's copy that `Theme` adds, and the ids that `ClassAnchors` lists for the link check. It points RDoc's template folder at `lib/rdoculous/theme/folio/`, so every page, partial, and `_head.rhtml` comes from there, and RDoc renders each partial by its name from that folder, since none of Aliki's templates run. RDoc pastes `_head.rhtml` into each page before it renders the page, so folio's renders `Templated`'s head by its full path, and that head preloads the fonts folio names.
- **The search is Aliki's.** Folio copies Aliki's search scripts and its highlighters of C and shell from Aliki's folder, unchanged, and `theme.js` connects them to folio's field and list. Aliki's `aliki.js` stays out: it builds Aliki's sidebar and contents.
- **The templates hold markup; Ruby objects hold the decisions,** and those in `Templated`'s namespace serve every theme of its own templates. `Chapter` is a section of a class page; `Group` and `MethodGroup` are its constants, its attributes, and its methods of one type and visibility, each answering the ids Aliki's page gives it; `Constant`, `Attribute`, and `Routine` say how one member is written; `Signature` is one line of a method's signature in parts; `Description` is the class's comment as the page shows it; `ClassIndex` is the index's list of classes; and `Versions` picks the versions the running head links. Each is tested without a build.
- **A class page's right margin lists the class's ancestors** in the order Ruby looks a method up, as far as RDoc has read them: the class, the modules it includes with the latest first, then each superclass and its modules, each labeled by how it got there. `Templated::Ancestors` takes that order from RDoc's `ancestors`, which follows Ruby's, so it never sorts or guesses; a module that RDoc hasn't read, such as `Comparable`, shows by its name, and so does the first superclass RDoc hasn't read, such as `Object`, which ends the list.
- **`Templated`'s `theme.js` adds what only a browser can know,** for folio as for every theme of its own templates, and finds the elements it works on by the data attributes in folio's templates: the toggle, the search, the prose headings in "On this page", the mark on the reader's section, and a scrolling region around each table. Without it, a page still reads in the reader's system scheme, its versions still open as a list, and its members are still listed; only the search and the toggle need it.
- **The fonts are files of each version's docs,** as RDoculous' other libraries are. Archivo and JetBrains Mono are under the OFL, and each font's license file goes beside the fonts, so a copy of a version's folder keeps the notices.

## Why it has this shape

### Templates of its own

RDoculous' default theme changes Aliki through partials, so each move of the RDoc pin brings Aliki's fixes. Folio changes the structure of every page: the running head, the margins, and a class page's entries have no counterpart in Aliki's markup, and no hook of Aliki's would place them. So folio renders its own templates, and a move of the pin reaches folio only through what its templates read: RDoc's objects, Aliki's search, and Darkfish's way of rendering a page.

### The class's title heading

When a class's comment opens with a heading whose text is the class's full name or its last name, such as `= Teapot::Kettle` or `= Kettle`, folio leaves that heading out. The left margin already shows the class's name as the page's title, and a page has one top heading, so a reader who moves by headings with a screen reader meets the name once. A leading heading with any other text stays, and so does every later heading.

`Description` leaves the heading out of RDoc's markup document before RDoc's formatter renders it, so no HTML that RDoc wrote is edited. RDoc keeps each comment's parsed document for later reads (RDoc 8.1.0's `RDoc::Comment#parse`), so `Description` builds a new document without the heading and leaves RDoc's as it was.

### The versions in the running head

The running head links the version listed first, usually trunk, the latest release, and the version being read, beside one another, and every version in a list under "All versions" when there are more. Two versions show as two links; twenty show as three links and a list, so the head keeps its size.

### The colors of code

Code takes the colors of a11y-syntax-highlighting's light-on-light and dark-on-dark theme, as published, with its background. The published theme lists its colors for highlight.js's classes, so `code-colors.css` lists each color for the classes of RDoc's Ruby colorizer, of the TextMate scopes that `CodeBlock` writes, and of Aliki's C and shell highlighters, that mean the same token. RDoc writes one class, `ruby-value`, for both numbers and symbols, so both take the color of a number. The colors go through `light-dark()`, so the toggle switches them with the rest of the page. Nothing in the mapping is a choice of folio's, so it is `Theme::CodeColors`'s `code-colors.css`, which any theme can link and folio links before its own style sheet; the port sits between SPDX snippet comments there, and folio copies its license notice beside the style sheets.

### Graded alerts

GitHub tells its five alerts apart by color. Folio has one tint, kept for where the reader stands, so it grades the alerts in ink instead: a note between two rules, a tip in a hairline box, an important note in a heavy box, a warning under an inverted band, and a caution inverted whole. A caution sets the opposite `color-scheme` on itself, so its links and code invert with it.

### The scheme toggle

The toggle has two states: follow the system, or show the opposite of what the system shows. Pressing it again returns the page to the system's scheme rather than pinning it. The choice lives in `localStorage` and in the page's `color-scheme` meta element, which the style sheet reads, so the page paints in the right scheme before any script but the head's one line runs.

## Traps

- **A class page's ids are the link check's.** The test that compares a built page's ids with what RDoculous notes lists the ids that only folio's templates give. A new id in a template goes in that list, and an id of Aliki's that folio's template drops fails the test.
- **A link to the title heading folio leaves out leads nowhere,** and the link check reports it, since the page has no such id.
- **Templates render in the generator's binding,** where `RDoc` means `RDoc::RDoc`. Name RDoc's classes from the top, as `::RDoc::NormalClass`, and RDoculous' as `RDoculous::...`.
- **Folio's partials share one binding per page,** as Aliki's do, so a local set in one partial is visible in the next. Folio's locals start with `folio_`.
- **`light-dark()` resolves where a color is computed.** An element that sets `color-scheme`, such as a caution, sets its `color` and `background` again from the tokens, or it keeps its parent's colors.
- **JetBrains Mono draws `<=>` and `!=` as ligatures.** Every rule that sets the monospace face turns ligatures off, so Ruby's notation shows its characters.
- **The class's heading sits in the left margin, outside `<main>`,** whose accessible name comes from that heading through `aria-labelledby`.

## What it doesn't do

- Folio doesn't number the lines of a source file's listing.
- It colors `ruby-value` symbols as numbers, since RDoc doesn't tell the two apart.
- It finds only a run's classes, modules, constants, and methods in the search, as Aliki does.
