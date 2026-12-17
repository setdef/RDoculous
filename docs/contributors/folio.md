# The folio theme

This page is for people who change the folio theme. [How RDoculous builds a site](building-a-site.md) says how a theme fits into a build; this page says how folio is put together, and why.

## The idea

Folio sets each page as a sheet of a standards manual. A running head across the top holds the project, the search, the versions, and the scheme toggle. A left margin holds the page's name and the index; the reading column holds the page; a right margin holds what helps the reader move through it. Folio sets the page in one ink on one paper, with rules that open each major block and part its entries, and uses one tint only to mark where the reader stands: the current version, page, and section. Folio sets a link in running text in a darker link color with a full underline, so the tint never has to mean "link".

A class page reads as a dictionary. Each member's Ruby notation, such as `::new`, `#brew`, or `::MAX_CAPACITY`, sits flush left in a gutter, and the member's signature and text follow it. The notation is Ruby's, so a reader who knows Ruby reads it without a legend.

## How the pieces fit

- **Folio is a theme of its own templates.** It keeps everything the default theme's generation does: the pages RDoc writes, the search index, the pages RDoculous adds, and the ids the link check reads. Every page and partial comes from folio's templates, and none of Aliki's run.
- **The search is Aliki's.** Folio copies Aliki's search scripts and its highlighters of C and shell unchanged, and the script that every theme of its own templates shares connects them to folio's field and list. Aliki's sidebar script stays out, since folio has no Aliki sidebar for it to build.
- **The templates hold markup, and Ruby objects hold the decisions,** which every theme of its own templates shares: how a class page divides into sections and groups of members, how a member and its signature are written, what the class's description shows, and which versions the running head links. So each decision is tested without a build, and a fix reaches every such theme.
- **A class page's right margin lists the class's ancestors** in the order Ruby looks a method up, as far as RDoc has read them: the class, the modules it includes with the latest first, then each superclass and its modules, each labeled by how it got there. The order is RDoc's list of ancestors, which follows Ruby's, so folio never sorts or guesses. A module that RDoc hasn't read, such as `Comparable`, shows by its name, and so does the first superclass RDoc hasn't read, such as `Object`, which ends the list.
- **A script adds what only a browser can know:** the search, the toggle, the prose headings in "On this page", the mark on the reader's section, and a scrolling region around each wide table. Without it, a page still reads in the reader's system scheme, its versions still open as a list, and a class page still lists its members.
- **The fonts are files of each version's docs,** as RDoculous' other libraries are, so a reader's browser loads them from the site and from no other server. Archivo and JetBrains Mono are under the OFL, and each font's license goes beside the fonts, so a copy of a version's folder keeps the notices.

## Why it has this shape

### Templates of its own

RDoculous' default theme changes Aliki through partials, so each move of the RDoc pin brings Aliki's fixes. Folio changes the structure of every page: the running head, the margins, and a class page's entries have no counterpart in Aliki's markup, and no hook of Aliki's would place them. So folio renders its own templates, and a move of the pin reaches folio only through what its templates read: RDoc's objects, Aliki's search, and Darkfish's way of rendering a page.

### The class's title heading

When a class's comment opens with a heading whose text is the class's full name or its last name, such as `= Teapot::Kettle` or `= Kettle`, folio leaves that heading out. The left margin already shows the class's name as the page's title, and a page has one top heading, so a reader who moves by headings with a screen reader meets the name once. A leading heading with any other text stays, and so does every later heading.

Folio leaves the heading out of RDoc's markup document before RDoc's formatter renders it, so no HTML that RDoc wrote is edited. RDoc keeps each comment's parsed document for later reads (RDoc 8.1.0's `RDoc::Comment#parse`), so folio builds a new document without the heading and leaves RDoc's as it was.

### The versions in the running head

The running head links the version listed first, usually trunk, the latest release, and the version being read, beside one another, and every version in a list under "All versions" when there are more. Two versions show as two links; twenty show as three links and a list, so the head keeps its size.

### The colors of code

Code takes the colors of a11y-syntax-highlighting's light-on-light and dark-on-dark theme, as published, with its background. The published theme lists its colors for highlight.js's classes, so RDoculous's port lists each color for the classes that mean the same token in what RDoc's Ruby colorizer, `CodeBlock`, and Aliki's C and shell highlighters write. RDoc writes one class, `ruby-value`, for both numbers and symbols, so both take the color of a number. The colors go through `light-dark()`, so the toggle switches them with the rest of the page. Nothing in the mapping is a choice of folio's, so every theme of its own templates shares it and links it before its own style sheet, and the port's license notice goes beside the style sheets in each version's docs.

### Graded alerts

GitHub tells its five alerts apart by color. Folio has one tint, kept for where the reader stands, so it grades the alerts in ink instead: a note between two rules, a tip in a hairline box, an important note in a heavy box, a warning under an inverted band, and a caution inverted whole. A caution sets the opposite `color-scheme` on itself, so its links and code invert with it.

### The scheme toggle

The toggle has two states: follow the system, or show the opposite of what the system shows. Pressing it again returns the page to the system's scheme rather than pinning it. The choice lives in `localStorage` and in the page's `color-scheme` meta element, which the style sheet reads, so the page paints in the right scheme before any script but the head's one line runs.

## Traps

- **A class page's ids are the link check's.** The test that compares a built page's ids with what RDoculous notes lists the ids that only folio's templates give. A new id in a template goes in that list, and an id of Aliki's that folio's template drops fails the test.
- **A link to the title heading folio leaves out leads nowhere,** and the link check reports it, since the page has no such id.
- **RDoc reads `_head.rhtml` only from the theme's folder and pastes its text into each page** (RDoc 8.1.0's `RDoc::Generator::Darkfish#assemble_template`), so folio keeps one, which renders the head that every theme of its own templates shares by its full path.
- **Templates render in the generator's binding,** where `RDoc` means `RDoc::RDoc`. Name RDoc's classes from the top, as `::RDoc::NormalClass`, and RDoculous' as `RDoculous::...`.
- **Folio's partials share one binding per page,** as Aliki's do, so a local set in one partial is visible in the next. Folio's locals start with `folio_`.
- **`light-dark()` resolves where a color is computed.** An element that sets `color-scheme`, such as a caution, sets its `color` and `background` again from the tokens, or it keeps its parent's colors.
- **JetBrains Mono draws `<=>` and `!=` as ligatures.** Every rule that sets the monospace face turns ligatures off, so Ruby's notation shows its characters.
- **The class's heading sits in the left margin, outside `<main>`,** whose accessible name comes from that heading through `aria-labelledby`.

## What it doesn't do

- Folio doesn't number the lines of a source file's listing.
- It colors `ruby-value` symbols as numbers, since RDoc doesn't tell the two apart.
- It finds only a run's classes, modules, constants, and methods in the search, as Aliki does.
- It lists a module that a class and one of its superclasses both include twice, as RDoc's list of ancestors does (RDoc 8.1.0's `RDoc::NormalClass#ancestors`), where Ruby looks it up once.
