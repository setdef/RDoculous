# The folio theme

This page is for people who change the folio theme. [How RDoculous builds a site](building-a-site.md) says how a theme fits into a build; this page says how folio is put together, and why.

## The idea

Folio sets each page as a sheet of a standards manual. A running head across the top holds the project, the search, the versions, and the scheme toggle. A left margin holds the page's name and the index; the reading column holds the page; a right margin holds what helps the reader move through it. Folio sets the page in one ink on one paper, with rules that open each major block and part its entries, and uses one tint only to mark where the reader stands: the current version, page, and section. Folio sets a link in running text in a darker link color with a full underline, so the tint never has to mean "link".

A class page reads as a dictionary. Each member's Ruby notation, such as `::new`, `#brew`, or `::MAX_CAPACITY`, sits flush left in a gutter, and the member's signature and text follow it. The notation is Ruby's, so a reader who knows Ruby reads it without a legend.

## How the pieces fit

- **Folio is a theme of its own templates.** It keeps everything the default theme's generation does: the pages RDoc writes, the search index, the pages RDoculous adds, and the ids the link check reads. Every page and partial comes from folio's templates, and none of Aliki's run.
- **The search is Aliki's.** Folio copies Aliki's search scripts and its highlighters of C and shell unchanged, and the script that every theme of its own templates shares connects them to folio's field and list. Aliki's sidebar script stays out, since folio has no Aliki sidebar for it to build.
- **The templates hold markup, and Ruby objects hold the decisions,** which every theme of its own templates shares: how a class page divides into sections and groups of members, how a member and its signature are written, what the class's description shows, and which versions the running head links. So each decision is tested without a build, and a fix reaches every such theme.
- **A script adds what only a browser can know:** the search, the toggle, the prose headings in "On this page", the mark on the reader's section, and a scrolling region around each wide table. Without it, a page still reads in the reader's system scheme, its versions still open as a list, and a class page still lists its members.
- **The fonts are files of each version's docs,** as RDoculous' other libraries are, so a reader's browser loads them from the site and from no other server. Archivo and JetBrains Mono are under the OFL, and each font's license goes beside the fonts, so a copy of a version's folder keeps the notices.

## Why it has this shape

### Templates of its own

RDoculous' default theme changes Aliki through partials, so each move of the RDoc pin brings Aliki's fixes. Folio changes the structure of every page: the running head, the margins, and a class page's entries have no counterpart in Aliki's markup, and no hook of Aliki's would place them. So folio renders its own templates, and a move of the pin reaches folio only through what its templates read: RDoc's objects, Aliki's search, and Darkfish's way of rendering a page.

### The scheme toggle

The toggle has two states: follow the system, or show the opposite of what the system shows. The choice lives in `localStorage` and in the page's `color-scheme` meta element, which the style sheet reads, so the page paints in the right scheme before any script but the head's one line runs. Code takes its colors from one style sheet that every theme of its own templates links, and its colors go through `light-dark()`, so the toggle switches them with the rest of the page.

## Traps

- **A class page's ids are the link check's.** The test that compares a built page's ids with what RDoculous notes lists the ids that only folio's templates give. A new id in a template goes in that list, and an id of Aliki's that folio's template drops fails the test.
- **Templates render in the generator's binding,** where `RDoc` means `RDoc::RDoc`. Name RDoc's classes from the top, as `::RDoc::NormalClass`, and RDoculous' as `RDoculous::...`.
- **Folio's partials share one binding per page,** as Aliki's do, so a local set in one partial is visible in the next. Folio's locals start with `folio_`.

## What it doesn't do

- Folio doesn't number the lines of a source file's listing.
- It finds only a run's classes, modules, constants, and methods in the search, as Aliki does.
