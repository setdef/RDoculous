# The kumiko theme

This page is for people who change the kumiko theme. [How RDoculous builds a site](building-a-site.md) says how a theme fits into a build, and [the folio theme](folio.md) says what every theme of its own templates shares; this page says how kumiko is put together, and why.

## The idea

Kumiko sets a class page as a mosaic of square, hairline-ruled modules, each headed by a tab: a label only as wide as its text, on the module's top edge, after a short red mark. The first screen of a class page holds the class's description beside its ancestors, constants, attributes, and every method's signature with a one-line summary, so a reader sees the whole class at once. Below the mosaic, each member is one row: its signature on the left, its text on the right.

A guide, a source page, or a folder's index reads in one calm module at a reading measure, with generous leading, between the index and "On this page". The page sits on a bright white or near-black ground, with neutral grays for fills and hairlines and one red for the tabs, the marks, the current version, links, and fills. Every module is flat and square-cornered, without a shadow.

## How the pieces fit

- **Kumiko is a theme of its own templates,** as folio is. It keeps the default theme's generation, its search, and the pages RDoculous adds, and every page and partial comes from kumiko's templates.
- **It shares the parts that would be the same in any theme:** a class page's sections, groups, and members, each method's signature, the class's description without its title heading, the ancestors, the index of classes, the versions the bar links, the colors of code, and the script that adds the search, the toggle, and the headings of "On this page". A member's text in one line is shared too: only kumiko shows it today, but nothing in it is kumiko's decision.
- **The first screen lists a class's members by kind,** whichever section of the page holds them, since a reader looks for a member by its kind first. That grouping is kumiko's decision, so it stays with kumiko.
- **A caution redefines the palette for its content.** The caution is a module of solid red, so inside it every ink is the red's white and every fill is the red itself, and a list's markers, a table's header, and a quotation stay legible without a rule for each. A rule for new content in prose needs no rule for the caution, as long as it reads the palette's colors.
- **Kumiko's own script only places "On this page"** on a narrow window. Everything else that only a browser can know comes from the shared script.
- **The fonts are files of the site,** in `theme/` with kumiko's style sheets and scripts, and each font's license beside them, as folio's are.

## Why it has this shape

### The mosaic and its rows

A class page answers "what does this class have?" before "what does this member do?", so the first screen lists every member by kind, each with the first sentence of its text, beside the description, and each member's row below sets its signature beside its text.

### "On this page" on a narrow window

"On this page" is a module that folds, a native `<details>`. When the window has no room for it beside the page, it sits closed under the page's title. A class page's markup puts it under the title, and the grid places it in the column beside the page on a wide window. A guide's title is the first heading of the guide's own text, which kumiko can't put markup into, so kumiko's script moves the disclosure under that heading on a narrow window, and back to its column when the window widens. Without scripts, a class page's list stays open where its markup puts it, and a guide's stays hidden, since only the shared script fills it.

## Traps

- **A class page's ids are the link check's.** The test that compares a built page's ids with what RDoculous notes lists the ids that only kumiko's templates give, such as the mosaic's module headings. A new id in a template goes in that list.
- **Kumiko's partials share one binding per page,** as folio's do. Kumiko's locals start with `kumiko_`, and the shared head's with `templated_`.

## What it doesn't do

- It carries Latin faces only. A page in Japanese, Chinese, or another script draws those characters from the reader's system fonts.
- It colors `ruby-value` symbols as numbers, since RDoc doesn't tell the two apart.
- It finds only a run's classes, modules, constants, and methods in the search, as Aliki does.
