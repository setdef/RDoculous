# How RDoculous builds a site

This page is for people who change how RDoculous builds a site. [The command-line reference](../reference/cli.md) says what a build does for its users, and the doc comments in `sig/` say what each class does. This page says how the parts fit, and why they have the shape they do.

## The shape of a build

- **The command line** comes from one spec, `rdoculous.usage.kdl`, which ferro-usage_lib parses arguments by and writes `--help` from. The gate fails when the command-line reference isn't what `usage` generates from it, so no option is described twice.
- **The domain** works out what a site holds: a `Project`'s versions (trunk, and the newest patch release of each minor version), its `Settings`, and the `Site` that writes each version's docs, the `Switcher` between them, and the front page.
- **The adapters** reach outside the process: `Git` reads each version's files, and each version's docs come from runs of RDoc with RDoculous's theme and parsers.

Two rules hold everywhere RDoculous changes RDoc. Each change prepends to one RDoc method, so a new RDoc that changes the method fails the tests. And RDoculous never edits HTML that RDoc wrote: a page is output, and a change that searches it for a marker breaks silently when RDoc moves the marker.

## RDoc runs in the same process

RDoculous runs the RDoc it pins, with its changes, on every version. Running the RDoc that a version's bundle locks would break on any version whose bundle no longer installs, and would render each version with different fixes. RDoc changes the current folder while it writes, so versions build one after another, never in threads.

## A version's files go through a temporary folder

RDoc reads files from disk, so each version's selected files are written as plain files into a fresh folder, and RDoc reads only that folder. Two traps make this the safe shape:

- A symbolic link could point anywhere on the computer, and RDoc would publish what it points to. A release keeps only the files git stores as plain files, and trunk only a file whose real path is the path git lists.
- RDoc reads every `.rbs` under its root's `sig/`, whatever files it was given.

A version's tree is listed once, by the `Revision` that its `Release` or `Trunk` holds, and every read of the version's files, the pages' and the linked files', takes its paths from that one listing. Two listings could differ if `HEAD` moved between them.

A release's files come from `git ls-tree` and `git cat-file`, not `git archive`, which leaves out what a version's `.gitattributes` marks `export-ignore`, as a project may mark `doc/`.

The folder doesn't keep RDoc's `:include:` directive in, since RDoc follows a path such as `../../.ssh/id_ed25519` out of it. So `IncludedFiles` stops the build when the file RDoc found is outside the folder. It checks the file RDoc found, not the directive's path, so it repeats none of RDoc's search.

## Linked files reach the site at the path the page gives

A Markdown page that shows `../images/chart.png` works on GitHub, and RDoc keeps each page in its file's folder, so the URL leads to the same path on the site as in git. RDoculous copies each file a page links to or shows to that path, and never changes a URL to a file.

- **Only the files pages use, and only the version's files.** Copying folders by name would publish unused images and drafts, and miss files such as the `LICENSES/*.txt` a README links to. RDoc's `--copy-files` takes its list before any page renders, so it can't follow the pages' links. A URL that leaves the version, by a scheme, by `//`, or out of the root with `..`, copies nothing.
- **A path from the root leads from the page.** GitHub leads `/doc/images/chart.png` from the root of the repository, and a browser would lead it from the root of the server. `RootLinks` gives RDoc the URL as a browser reads it from the page, before RDoc writes the link.
- **A link to a source file leads to its class's page.** RDoc doesn't write a page for a file in `lib/` or `sig/`, so a guide's link to `../lib/shop/cart.rb` leads to the page of the class whose name matches the path by Ruby's naming convention, or else of the nearest module that matches its folders. RDoc's record of the classes a file defines can't tell the file's class from the modules around it. The comparison ignores case and underscores, so `Shop::HTMLReceipt` matches `html_receipt.rb`.

### Traps

- **The order of the prepends matters.** `FileLinks` must read a URL before `SourceLinks` sends it to a class's page, or it would copy the class's page as a file; `RootLinks`, prepended last, runs first, so the others read an ordinary relative URL. `lib/rdoculous.rb` holds that order.
- A URL in a tag of raw HTML stays as written, so one that starts with `/` leads to the root of the site, not of the repository.
- A relative URL in a comment in `lib/` leads from the folder of its class's page, such as `Shop/`, as a browser reads it.

## Markdown renders as GitHub renders it

A reader who knows a project from GitHub expects its Markdown files to read the same on the site. RDoc's Markdown is another dialect, so `GitHubMarkdown` renders each `.md` file with commonmarker 3, which wraps comrak and has GitHub's documented extensions; the wrappers of cmark-gfm, commonmarker 0.23 and markly, had footnotes alone. Comments in Ruby and RBS files, and `.rdoc` files, stay RDoc's, since GitHub doesn't render them.

- **Each file is parsed once, and its links are led on each rendering.** RDoc renders the main page twice, at two paths, and a link to a source file needs class pages that exist only once RDoc has parsed every file.
- **Only an example's README is shared between runs,** since the docs' Examples section and the viewer both read it, and it is forgotten when the version's build ends, so a build holds one version's Markdown at a time.
- **Headings keep GitHub's ids, with GitHub's `user-content-` prefix,** so no heading can take an id that RDoc's theme uses, today or after it adds one. A link to a heading leads to its prefixed id. A heading's id comes from a render of its page, because commonmarker's nodes don't expose ids and a repeated heading's number follows render order; that render is kept for every later link to the page. `rdoculous.js` scrolls to the prefixed place for a URL copied from GitHub, which names a heading without the prefix.

### Fenced blocks are colored before the page is sanitized

`CodeBlock` replaces each fenced block that names a language with colored HTML, once, when the file is parsed, so the page's two renderings, one for its links and one for its ids, share it. GitHub colors a block by the first word of its info string, for the languages Linguist lists.

- **Ruby comes from RDoc's colorizer.** A block that names Ruby (`ruby`, or an alias Linguist lists, such as `rb`) is written with classes such as `ruby-keyword`, which Aliki's style sheet colors in both themes. The colorizer reads Ripper's tokens, so it follows the Ruby that RDoculous runs, where a grammar written for a text editor misreads syntax such as an endless `def`, and it colors Ruby that doesn't parse.
- **Every other language comes from commonmarker's syntax highlighter,** which writes a span for each scope of a TextMate grammar. With `theme: ""` it writes the scopes as classes, not as styles that the sanitizer would remove. `CodeBlock` gives each class the prefix `hl-`, because scope names such as `source`, `meta`, and `class` are ordinary words that the theme's rules or a project's raw HTML could meet. `Allowlist` keeps a class on a `span` or a `pre` only when it matches `Colors::SCOPE`, and `rdoculous.css` colors a few scopes (keyword, string, constant, entity, comment) with Aliki's colors, so a scope the style sheet doesn't name has the color of the scope around it. Punctuation is one of those scopes, so a brace, a comma, or an angle bracket has the color of the text or the scope around it.
- **A raw `<span class="hl-keyword">` is colored too.** The prefix keeps the vocabulary apart from the theme's, and nothing in it hides or moves an element.
- **A language that the grammars lack,** such as `nosuch`, is written as a block of plain scopes: no color, and the same text.

### Why the page is sanitized afterward

GitHub keeps some raw HTML, such as `<details>` and `<picture>`, and removes the rest. commonmarker has no tag filter, so RDoculous renders raw HTML unchanged and sanitizes the whole page.

- **The allowlist is html-pipeline's.** GitHub's list isn't public; html-pipeline began as GitHub's pipeline, so its list is the nearest public one. RDoculous depends on the gem for it rather than copy it, and adds what commonmarker writes for alerts, footnotes, math, task lists, and heading anchors.
- **selma applies it.** sanitize, on Nokogiri, was the other engine that holds html-pipeline's list, and Nokogiri doesn't build its libxml2 on macOS without `xz`.
- **The page keeps only commonmarker's classes, the classes that color a block of code, and the task list's checkboxes,** since a class in raw HTML would restyle the page with the theme's rules, and the allowlist's `<input>` would otherwise let a project put a field on the page. The ids and names of raw HTML get the prefix too.

### Traps

- An id in raw HTML that starts with `user-content-`, or looks like a footnote's (`fn-1`), stays as written, since RDoculous can't tell it from one commonmarker wrote.
- html-pipeline caps the sanitizer's memory at 5 MB for a page (#62).
- selma 0.5.4 removes a relative URL without a slash, such as `chart.png` (#56), so RDoculous writes `./` before it first. A URL that is only a query, such as `?plain=1`, loses its URL.
- html-pipeline 3.2.4 warns as it loads, which fails the tests, so `allowlist.rb` loads it with warnings off.
- selma's library loads on macOS 27 only with its debug info, which `mise.toml` keeps.

## A file RDoc can't parse is left out

A project's old releases hold files that today's parsers can't read, such as a signature that RBS can't parse, and a release can't change. RDoc stops at the first file whose parser raises, so such a project could never build its site. RDoculous leaves the file out of that version's docs, prints a line that names it, and builds the rest.

- **The rescue wraps the parser's scan,** so RDoc doesn't print its note about the file's syntax.
- **The report leaves RDoc through its store,** which holds one run, because RDoc's options can't carry the stream and the version's label.

### Traps

- RDoculous's `Error` must pass the rescue: a build that left out a file whose `:include:` leads outside the version would publish the rest.
- RDoc passes RBS the text without a file name, so RBS's message names the file `a.rbs`; RDoculous drops that name, since the report gives the path.

## The theme

RDoculous's theme, `Theme`, is RDoc's Aliki theme with RDoculous's partials rendered through RDoc's hooks.

- **A factory carries the switcher.** RDoc makes a run's generator with only its store and options, so `Theme::Factory` stands in for the generator's class and passes each version's switcher to the theme it makes.
- **Partials, not copies of templates.** Aliki's templates stay Aliki's, so each move of the RDoc pin brings their fixes, and RDoculous copies none of RDoc, which is under the Ruby license or GPL-2.0.
- **The style sheet and the script go in through RDoc's options and a partial,** since RDoc renders Aliki's page head without a hook. A project's `style-sheet` follows RDoculous's.

### The switcher

The switcher is a `<details>` element right after Aliki's header, so a reader can open it and follow a link without JavaScript, and a crawler reads the list. Aliki's script shows the sidebar, and a switcher inside the header would need a copy of Aliki's header. Every version's pages are built on every build, so each switcher holds the full list, and a new release reaches every version without a script.

A site with one version has nothing to choose, so its pages have no switcher. The room the header makes for a switcher is set by `:has` selectors, rather than by a class `Theme` puts on the page, which would be a second record of whether there is a switcher.

On a phone, 479 pixels wide or narrower, the header gets a second row for the switcher, and the title wraps rather than shrink to a few letters. Aliki sizes its sidebar and scroll margins from its header's height, so `rdoculous.css` repeats Aliki's 64 pixels, and a test fails when Aliki's value moves. The breakpoint is below 480 pixels so a phone in landscape keeps one row, and no rule reads the screen's height, because an open keyboard shortens it.

### The sidebar

Aliki renders the sidebar on every page, and a page's title takes a walk of its document, so the theme builds the tree of a version's pages once. It builds two trees: the sidebar's leaves out the pages that `hide` covers, and the folders' indexes are built from every page, so a link to the index of a hidden folder still leads somewhere. A title sits inside the link to its page, and HTML doesn't allow a link inside a link, so headings render their links as plain labels there.

The sidebar's sections are folders. Each section gives its pages to a `Folder` rooted at the whole folder names in its pattern before the first wildcard, called by the section's anchor text, so the folders inside a section keep their paths from the version's root and their links to their indexes stay right. Every file a pattern covers is inside those folders, since `File.fnmatch?` matches the text before the first wildcard as written.

- **A section without a pattern is a different kind of section,** `CatchAllSection`, and so is the automatic Pages section, so no section asks whether it has a pattern. It takes the pages that no section with a pattern takes, wherever the settings list it.
- **Each folder carries the calls that apply to it,** and passes them to the folders it makes, so a `call` inside a section reaches every folder and page of that section and no other. A section's calls are the file's top-level calls and its own, ordered by their place in the file, so "the first path call wins" means the first in the file whichever scope it sits in.
- **Rewriting stops at the first path call that matches.** Calls apply one by one, and once a path call has given the text as written, the regular expressions after it leave it whole; a path call's text is never humanized, so a project can write any anchor text.
- **A regular expression reads a heading's text, not its HTML.** RDoc writes a heading's formatting, such as `<code>`, into a page's title, and a pattern written against the text a reader sees would miss it or break a tag. So a call rewrites the title's plain text, and the sidebar shows the result escaped, without formatting; a title that no call changes keeps its formatting.
- **Only the docs get the settings' sections and calls.** The viewer's pages are paths from `examples/`, and patterns are paths from the repository's root, so the viewer keeps one Pages section until a section of the examples can be a separate site (#69).

### Traps

- Aliki's partials share one binding per page, so a local set in one partial is visible in the next; RDoculous's partials use names Aliki's don't.
- RDoc joins a partial's name to Aliki's folder with `Pathname#+`, so RDoculous passes its partials by full path.
- Naming `RDoc::Generator::Aliki` before `rdoc/rdoc` loads makes Ruby warn of a circular require, which fails the tests.

## Examples have a separate viewer

A project's examples are for trying the library before choosing it, so they sit beside the docs, not among the guides and the reference. Each version's examples get a second run of RDoc, over the example files alone, with the same theme, into the version's `examples/` folder. Each run has a store, so the viewer's sidebar and search hold only the examples, and the docs' hold none.

- **The viewer's root is `examples/`,** so each example's page lands where a project's Markdown link to it leads, and every module that reads a URL learns that root from RDoc's options, which exist before RDoc parses a file.
- **The docs render first.** RDoc refuses to write into a folder that exists without its `created.rid`, and the viewer's links to source files need the docs' class pages.
- **A Ruby example gets RDoculous's parser,** chosen by the part that the run renders, because RDoc's Ruby parser would add the example's classes to the reference. Only the viewer's run reads the example files, and no path says so: RDoc's documented way to add a parser matches the file's absolute path in the temporary folder, where `lib/shop/examples/cart.rb` looks like `examples/cart.rb`, and registers the pattern for every run.
- **Signatures in `sig/examples/` aren't sources,** so RDoc never parses them. A parser that gave them no classes would still warn of each one RBS can't read.
- **The search finds examples by path and guides by title,** since Aliki's index lists only classes, modules, constants, and methods. An example's path holds the folder names a reader searches for, and a guide's first heading says more than its file name.

### Which comment leads

RDoc keeps a comment only with the code below it, never with the file, so RDoculous finds an example's leading comment itself, by line patterns. They match lines, not Ruby, so a line in a heredoc that starts with `#` can read as a comment. Prism would tell the two apart, at the cost of a second walk over the source. RDoculous gives the comment the example's path in the version, since RDoc names that file in its warning about a directive, and the viewer's run reads each example by a path from its own root.

### The Examples section

The docs' sidebar lists each example by its README's title, grouped by folder or by the `examples` setting's patterns. Group titles come from dry-inflector, which carries English plurals so RDoculous doesn't carry them. Checked 2026-12-12 with dry-inflector 1.3.1 on Ruby 4.1.0-preview2 (macOS, arm64): `require "dry/inflector"` loads 6 files, all its own, with no dependencies or C extensions. ActiveSupport's inflector loads 31 files from three gems, and its gem would add 11 gems to the app, two of which compile C extensions on each platform.

## Pages RDoc doesn't write

Sites that projects published before RDoculous have pages at two paths RDoc doesn't write, and other sites link to them: the main page at its file's path, such as `README_md.html`, and an `index.html` in each folder of pages. The theme renders both through the same method Aliki renders every page with, so each has the switcher and the sidebar, and no HTML is edited.

A main page in a folder, such as `profile/README.md`, renders at two paths, `index.html` and `profile/README_md.html`, and one relative URL can't lead to the same file from both. So each page leads its links from the path it renders at. A `<base href>` on `index.html` would break the theme's links.

### Traps

- RDoc writes a dot in a folder's name as an underscore in its pages' path (`v1.0` becomes `v1_0`), so a folder's index takes its path from RDoc.
- Aliki takes a page's description from its first run of words that ends with a period and has neither a slash nor a colon, so an index's text is a sentence without a path.
- A tag in a raw HTML block on a main page in a folder leads its relative URLs from the root.

## The front page

The front page is HTML that RDoculous writes, outside RDoc's templates. It links the style sheets of the latest release's pages, or trunk's, in the order those pages link them, and a test compares the two. Aliki's layout assumes a header and a sidebar, so the front page's `<body>` has the class `rdoculous-front-page`, which `rdoculous.css` lays out as a block. A project's style sheet can rely on that class.

## The output folder is replaced whole

A build writes the site into a new folder beside the output folder, then renames it into place, so a reader never sees half a build, and a failed build, or one that Ctrl-C stops before the swap, changes nothing. The swap renames the old output folder aside, renames the new folder into its place, and deletes the old one, with `Thread.handle_interrupt` holding back a signal (SIGINT and SIGTERM on Ruby, and so Ctrl-C) until the deletion ends. Deleting the old folder first would leave the output folder missing for the length of the deletion, and a signal during a large site's deletion would leave it partly deleted. The cost is that Ctrl-C waits for that deletion, and SIGKILL can still leave a folder named `.rdoculous-*` beside the output folder. A marker file, `.rdoculous-site`, tells a folder RDoculous built from one that holds a person's files; without it, `--output .` would delete the project. The new folder gets the mode the user's umask gives, so a web server that runs as another user can read it.

## Settings

A project's settings come from the checkout, before any version builds, so a wrong file stops the build first, and every version gets the same settings.

`rdoculous.schema.kdl` is the one description of the settings file, and RDoculous checks the file against it at run time, so what a release publishes as its schema is what it enforces. Neither ferro-kdl nor kdl-rb reads KDL Schema, and none of the implementations that kdl-org/kdl's README lists is a Ruby one that does (checked 2026-12-10), so `Schema` reads the rules RDoculous's settings need, and fails loudly at load on any other. A test fails when the schema file uses a rule `Schema` doesn't read.

- **A style sheet is checked against the commit that HEAD points to,** by the rules trunk reads every file by, which keeps the path inside the project, and each build writes it into a temporary folder from that commit, so a change that isn't committed never reaches the site. KDL Schema describes a file's shape, not the project it's read in, so this check sits outside the schema.
- **A main page is read from each version,** because each version takes its main page from its files, and a version without the file keeps its README. So a misspelled path builds every version with its README, silently.
- **A pattern of paths covers a file as a `.gitignore` pattern does,** by the file's path or the path of any folder it is in. `File.fnmatch?` lets a trailing `**` match one level only (on Ruby 4.1.0, `docs/**` matches `docs/a.md` and not `docs/a/b.md`), so matching the path alone would keep files two or more folders down in the site.
- **`exclude` leaves a file out of the copies too,** not only out of the pages, so a page that links to an excluded image doesn't publish it.
- **Faults give lines,** counted in bytes, since ferro-kdl gives byte offsets and counting characters would misplace a fault after a multibyte character.

## The link check

When a project opts in, the build checks the links in the project's pages and comments before it swaps the folder into place, so a broken link leaves the output folder as it was. Each run of RDoc notes, in its store, the links and anchors of the pages it writes while it writes them, and the check reads those notes once every version is written. Reading the finished pages again costs more than it finds: for setdef/RatatuiRuby's 4,274 pages (checked 2026-12-12 at RDoculous 609e3fb, Linux), the build took about a minute, reading and scanning the pages 23 to 25 seconds more, and checking their 1,399,803 links 16 to 17 seconds. RDoculous's page list, Aliki's sidebar, and the version switcher wrote most of those links, and each of the 267 broken ones was a link in a page's markup.

- **A link in RDoc's markup is noted as RDoc writes it.** RDoc writes each link through `gen_url`, after RDoculous's other prepends have led its URL from the page, so the note holds the URL the page has. RDoculous notes raw HTML through `accept_raw`, and a heading's id through `deduplicate_heading_id`, which has numbered a repeated heading by then.
- **A Markdown page is noted from the HTML RDoculous renders for it,** after the sanitizer, so the notes hold the ids the sanitizer prefixed, the ids of footnotes, and each link as it leads.
- **A class page's ids come from the store.** RDoc writes them in Aliki's class template, which has no hook, so `ClassAnchors` lists what the template writes: the class's heading, each section's, its constants', attributes', and methods', and a method's source when RDoc has it. A test compares the list with the page RDoc writes.
- **The templates' links go unchecked,** such as the sidebar's, the switcher's, and a folder index's, and so do RDoc's cross-references, which RDoc writes only to a page it has, and the ids that appear only in Aliki's templates, such as the search field's. A test reads every page of a built site, so a broken link in a template fails RDoculous's tests, never a project's build.

Ruby's standard library has no HTML parser, and Nokogiri has no precompiled gem for Windows on Arm, a platform RDoculous's lockfile lists (checked 2026-12-10, nokogiri 1.19.7). RDoc and commonmarker escape every `<` in a page's text, so `HtmlPage::Tag` reads tags with patterns. Raw HTML that breaks HTML's syntax can fool them.

A link off the site is skipped, so the check never makes a network request. The check and the copy of linked files read a URL the same way, so they agree on where it leads.

### Traps

- **A new Aliki can change a class page's ids.** The test that compares `ClassAnchors` with a built page lists the ids that only the templates give, so it fails on an id that `ClassAnchors` doesn't list.
- **The notes hold each page's path in its version, and the check puts the version's folder in front of it.** A page at `index.html` in the docs of `v1.2` is `v1.2/index.html` to the check.
- **A page that no run noted has no anchors.** A link to it with a fragment other than an empty one or `top`, such as a link to an id on a folder's index, leads nowhere.

## What it doesn't do

- It keeps nothing between builds, so every build rebuilds every version, and a new RDoculous reaches them all.
- A broken link in a release's docs fails every build of a project that checks links.
- The sidebar orders pages by their files' paths, not their titles.
- The viewer gives a page only to the Ruby and Markdown files of `examples/`, and a class's name in an example's comment isn't a link, since the viewer's store doesn't hold the reference.
