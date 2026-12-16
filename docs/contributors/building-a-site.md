# How RDoculous builds a site

This page is for people who change how RDoculous builds a site. The doc comments in `sig/` say what each class does; this page says how the parts fit, and why they have the shape they do.

## The shape of a build

- **The command line** comes from one spec, `rdoculous.usage.kdl`, which ferro-usage_lib parses arguments by and writes `--help` from. Each option is declared once, for parsing and for `--help`.
- **The domain** works out what a site contains: a `Project`'s `Versions`, its `Settings`, and the `Site` that writes each version's docs, the `Switcher` between them, the front page, and the libraries that pages load.
- **The adapters** reach outside the process: `Git` reads each version's files, or, for a project that git can't read, `FolderFiles` reads its folder, and each version's docs come from runs of RDoc with RDoculous's theme and parsers.

Two rules hold everywhere RDoculous changes RDoc. Each change to an RDoc class is a module prepended to it, and the project pins RDoc at an exact release in `Gemfile`, so a move of that pin that changes a method a module overrides fails the tests. And RDoculous never edits HTML that RDoc wrote: a page is output, and a change that searches it for a marker breaks silently when RDoc moves the marker.

Zeitwerk loads each file of `lib/` by the constant it defines, so no file prepends its module as it loads, which would make the order of the prepends the order in which Zeitwerk happens to load files. `lib/rdoculous.rb` prepends every module, in one list, once every file is loaded.

## RDoc runs in the same process

RDoculous runs the RDoc it pins, with its changes, on every version. Running the RDoc that a version's bundle locks would break on any version whose bundle no longer installs, and would render each version with different fixes. RDoc changes the current folder while it writes, so versions build one after another, never in threads.

## A version's files go through a temporary folder

RDoc reads files from disk, so each version's selected files are written as plain files into a fresh folder, and RDoc reads only that folder. Two traps make this the safe shape:

- A symbolic link could point anywhere on the computer, and RDoc would publish what it points to. RDoculous keeps only the files git stores as plain files, in trunk as in each release.
- RDoc reads every `.rbs` under its root's `sig/`, whatever files it was given.

Every read of a version's files, the pages' and the linked files', takes its paths from one listing of the version's tree, since two listings could differ if `HEAD` moved between them.

A release's files come from `git ls-tree` and `git cat-file`, not `git archive`, which leaves out what a version's `.gitattributes` marks `export-ignore`, as a project may mark `doc/`.

The folder doesn't keep RDoc's `:include:` directive in, since RDoc follows a path such as `../../.ssh/id_ed25519` out of it. So `IncludedFiles` stops the build when the file RDoc found is outside the folder. It checks the file RDoc found, not the directive's path, so it repeats none of RDoc's search. RDoc warns with the path of the page it reads in the temporary folder, such as when it can't find a file, so `IncludedFiles` gives each such warning the page's path in the version, which a maintainer can find in the project.

## A project that git can't read

RDoc builds docs in any folder, with or without git, so RDoculous does too. When git isn't on PATH, or no repository holds the folder RDoculous runs in, the project is that folder. Its one version is trunk, placed by `root` as for a project with no releases, and RDoculous says on standard error which folder it reads and why, since the site then has uncommitted changes. `Checkout.at` makes that choice once. Every other part reads files through the checkout it chose, `GitCheckout` or `FolderCheckout`, which answer the same questions: which files trunk has, which releases there are (`NoReleases` for a folder), and which files every version's docs are built from whatever the settings say. So a second kind of project adds a checkout, and the versions stay as they are.

- **RDoc chooses the files.** `RDocFiles` asks RDoc's `gather_files` which files RDoc reads in the folder when it runs there with no files named. Each folder's `.document`, the `exclude` and `apply_default_exclude` of `.rdoc_options`, the folders RDoc skips, such as `test/`, and the types it never parses apply as RDoc applies them, today and after a move of the pin. The settings' sections, `with-files`, `exclude`, and `main-page` then add and remove files as they do for a git repository. The `main_page` and `title` of `.rdoc_options` don't count, since the settings file has both, and two files would disagree.
- **What git says tells the two cases apart.** git exits with 128 outside every repository and in a repository it refuses, such as one that another user owns, so RDoculous runs git with `LC_ALL=C`, in which git writes its messages untranslated, and reads the folder only when git says that no repository holds it, or when git doesn't start. Any other failure stops the build, so RDoculous never builds a refused or broken repository from its working files. Under `LC_ALL=C`, git 2.53 on Linux and Windows and git 2.54 on macOS print `fatal: not a git repository (or any of the parent directories): .git` (checked 2026-12-16).
- **The files still go through the temporary folder,** so `IncludedFiles`, the rule for `sig/`, and the copies of linked files work as for a git repository.
- **A symbolic link counts only when its target is inside the folder.** RDoc follows every link, and a link to a file elsewhere on the computer would publish that file. A link whose target is inside is read as RDoc reads it.
- **The output folder is left out.** RDoc skips a folder that holds `created.rid`, which `FlaglessOutput` deletes, and `--output` defaults to `tmp/site`, inside the project, so a second build would read the first one's pages. `FolderFiles` leaves out every file under the output folder's real path. Like RDoc, it leaves out hidden files and folders, so `.git`, the folder in which RDoculous builds a site before the swap, and a file in a hidden folder are never read.

### Traps

- RDoc matches the patterns of `exclude` against each file's full path, since it walks the folder from its full path, so a pattern that matches a folder above the project leaves out every file, as it does when RDoc runs there.
- On Windows, a folder can have a short 8.3 name too, such as `RUNNER~1` in a GitHub runner's TMP. `File.realpath` keeps a short name, and `Dir.glob`, which RDoc lists a folder's files with, writes each folder by its long name, so `RealFolder` names the project's folder by its long names. Under its short name, the folder would hold none of the files RDoc gives.
- `RDoc::Options.load_options` reads `.rdoc_options` from the current folder, so `RDocFiles` changes into the project's folder for that read, which happens before any run of RDoc changes the current folder.

## Linked files reach the site at the path the page gives

A Markdown page that shows `../images/chart.png` works on GitHub, and RDoc keeps each page in its file's folder, so the URL leads to the same path on the site as in git. RDoculous copies each file a page links to or shows to that path, rather than to a separate folder with each URL changed to match.

- **Only the files pages use, and only the version's files.** Copying folders by name would publish unused images and drafts, and miss files such as the `LICENSES/*.txt` a README links to. RDoc's `--copy-files` takes its list before any page renders, so it can't follow the pages' links. RDoculous copies nothing for a URL that leaves the version, by a scheme, by `//`, or out of the root with `..`.
- **A path from the root leads from the page.** GitHub leads `/doc/images/chart.png` from the root of the repository, and a browser would lead it from the root of the server. `RootLinks` gives RDoc the URL as a browser reads it from the page, before RDoc writes the link.
- **A link to a file leads to the file's page, or else to the file.** Every file follows one rule, whatever its type and folder: a link leads to the page the run writes of the file, and RDoculous copies a file that has none, as it copies an image. A guide's link to `../lib/shop/cart.rb` leads to that file's page when its type is in the `with-files` of the section that holds it, and to a copy of the file otherwise, never to the page of `Shop::Cart`: on GitHub, such a link leads the reader to the file, and the reference's class pages are apart from the files. `FilePage` asks the run's store for the page RDoc writes of the file, rather than judging by the file's type, since which files a run reads depends on the settings, and RDoc writes a page of `README.MD` as of `README.md`.
- **A link leads to a page by one rule in either markup.** `PlacedStore#linked_page` gives the page that a link to a file of the version leads to, for `PageLinks` in RDoc's markup and for `Href` on a Markdown page, so a guide's link leads to the same page whichever markup it is written in. By its rule, RDoc would send a link to the main page's file to a page named after the file, and a link to a Ruby file without a listing, or to a Markdown file the run doesn't read, to a page no run writes.
- **A link to a file with a listing leads to the listing.** RDoc leaves a link to a file of any type but Ruby, RDoc, and Markdown as written, so a link to `demos/app.js` would lead to a copy of the file. When the file has a listing in the run, by the rule `Listing::Choice` picks the parser by, `FilePage` gives the listing as the file's page, and RDoculous doesn't copy the file, so a link leads to a listing exactly when the run writes one. RDoc sends a link to a Ruby, RDoc, or Markdown file to the page named after it whether or not a run writes that page, so `PageLinks` gives RDoc a link to such a file without a page in RDoc's `link:` notation, a path from the root that RDoc leads from the page and never sends to a page.

### Traps

- **The order of the prepends matters.** `FileLinks` must read a URL before `PageLinks` sends it to a page, or it would copy the page as a file; `RootLinks`, prepended last, runs first, so the others read an ordinary relative URL. `lib/rdoculous.rb` has that order.
- In a page that RDoc renders, such as a Ruby file's comments, a URL in a tag of raw HTML stays as written, so one that starts with `/` leads to the root of the site, not of the repository.
- A relative URL in a comment in `lib/` leads from the folder of its class's page, such as `Shop/`, as a browser reads it.
- RDoc gives `gen_url` a URL escaped for HTML, and writes the URL that reaches its own `gen_url` into the page unchanged, so a module that sends a link to another URL escapes that URL for HTML. RDoculous reads the escapes of a path in a link, such as `a%22b.md`, so a quote in the path would otherwise end the `href`.

## Markdown renders as GitHub renders it

A reader who knows a project from GitHub expects its Markdown files to read the same on the site. RDoc's Markdown is another dialect, so `GitHubMarkdown` renders each `.md` file with commonmarker 3, which wraps comrak and has GitHub's documented extensions. Of the extensions GitHub documents beyond the GFM spec, such as alerts and math, the wrappers of cmark-gfm, commonmarker 0.23.12 and markly 0.19.0, have footnotes alone (#51, checked 2026-12-12). Comments in Ruby and RBS files stay RDoc's, since GitHub doesn't render them, and so do `.rdoc` files, which GitHub renders with RDoc (github/markup's README, checked 2026-12-12).

- **RDoculous reads a Markdown file's bytes, not RDoc.** RDoc skips a file that isn't text in its encoding, so it would leave out a Markdown file that isn't UTF-8. So `Choice` answers that no Markdown file is binary, and `Reading` gives RDoc each one's bytes as UTF-8, with replacement characters where they aren't. Stopping the build at such a file would leave a release that holds one without a site, and a release can't change.
- **Each file is parsed once, and its links are led on each rendering.** RDoc renders the main page twice, at two paths, and a link's fragment leads to an id of the page it reaches, which RDoculous has only once RDoc has parsed that page's file.
- **Headings keep GitHub's ids, with GitHub's `user-content-` prefix,** so no heading can take an id that RDoc's theme uses, today or after it adds one. A link to a heading leads to its prefixed id. A heading's id comes from a render of its page, because commonmarker's nodes don't expose ids and a repeated heading's number follows render order; that render is kept for every later link to the page. `rdoculous.js` scrolls to the prefixed place for a URL copied from GitHub, whose fragment is a heading's id without the prefix.

### Fenced blocks are colored before the page is sanitized

`CodeBlock` replaces with colored HTML each fenced block that has a language in its info string, except a block of Mermaid, once, when the file is parsed, so the page's two renderings, one for its links and one for its ids, share it. GitHub colors a block by the first word of its info string, for the languages Linguist lists.

- **Ruby comes from RDoc's colorizer.** A block of Ruby (`ruby`, or an alias Linguist lists, such as `rb`) is written with classes such as `ruby-keyword`, which Aliki's style sheet has colors for in both themes. The colorizer reads Prism's tokens, so it follows the Ruby that RDoculous runs, where a grammar written for a text editor misreads syntax such as an endless `def`, and it colors Ruby that doesn't parse.
- **Every other language comes from commonmarker's syntax highlighter,** which writes a span for each scope of a TextMate grammar. With `theme: ""` it writes the scopes as classes, not as styles that the sanitizer would remove. `CodeBlock` gives each class the prefix `hl-`, because scope names such as `source`, `meta`, and `class` are ordinary words that the theme's rules or a project's raw HTML could meet. `rdoculous.css` has Aliki's colors for a few scopes, so a scope with no color there has the color of the scope around it.
- **A raw `<span class="hl-keyword">` is colored too.** The prefix keeps the vocabulary apart from the theme's, and nothing in it hides or moves an element.

### Math and diagrams are drawn in the reader's browser

GitHub draws math with MathJax and diagrams with Mermaid in the reader's browser (#58). commonmarker marks both, with `data-math-style` and `<pre lang="mermaid">`, and the sanitizer keeps the marks. `rdoculous.js` finds them, loads a library only on a page that has what it draws, and replaces each mark with its picture. A page that the browser can't draw still reads, since the marks hold the source. `CodeBlock` leaves a block of Mermaid alone, so its source isn't split into spans of a grammar's scopes.

- **The libraries are files of the site, not a CDN's.** Reading a page needs no other server, and no CDN's move or outage breaks a site that was published. The cost is size: `lib/rdoculous/libraries/` is about 6.5 MB (checked 2026-12-12). A site holds one copy, in `libraries/` beside the versions, because a copy in each version would multiply that. `data-libraries` on the script's tag holds the path from the page to that folder, and `latest/`, a copy of a version's folder, has the same path.
- **The files are the npm packages' files,** copied unchanged, and `REUSE.toml` lists each one's copyright and licenses. A move to a newer release copies the packages' files again, so a diff against the package shows no change of ours.
- **Each library's folder holds, in `licenses/`, the license of every package it bundles,** as each package publishes it, so a site that keeps the folder keeps the notices those licenses require. A package bundled at two versions has a folder for each. fastdom gives its license only in its README, and MathJax's TeX font only in its fonts' metadata, so their `LICENSE` files hold those words.
- **Mermaid's ELK layout is left out.** Mermaid's single-file build contains elkjs, whose licenses are EPL-2.0 or GPL-3.0-or-later, and `CONTRIBUTING.md` bars copying a copyleft file without the maintainer's permission. The build of an ES module and its chunks keeps elkjs in one chunk, which Mermaid imports only for a diagram that asks for the ELK layout. So RDoculous copies the module and every chunk but that one, and a diagram that asks for ELK stays as its source. Mermaid 12.4.1 uses ELK for flowcharts, class diagrams, and others unless told otherwise, so `rdoculous.js` sets its default layout to dagre.
- **MathJax draws with its TeX font.** Every file a site holds must be under a license whose only condition is keeping its notices (#58). MathJax's default font, New Computer Modern, is built from fonts under the GUST Font License, which is LPPL-1.3c, and under GPL-3.0-or-later, and both require whoever distributes a part of the font to do more than keep its notices. Its TeX font is built from Design Science's fonts, under OFL-1.1. So RDoculous copies `tex-svg-nofont.js`, which holds no glyphs, and the TeX font's `svg.js`, and `rdoculous.js` names the font.
- **MathJax gets assistive MathML, and no speech.** MathJax's speech and braille start a worker that fetches speech rules from a CDN, so `rdoculous.js` turns off the enrichment they build on, and loads assistive MathML for screen readers. Setting only the speech options leaves the worker running; the menu's `enrich` setting is what the worker follows.
- **A picture takes the place of Aliki's code box.** Aliki wraps each `pre` in a box with a copy button when the page loads, which can come before or after a library does, so the picture replaces the box when there is one.
- **Mermaid draws in the page's theme.** Aliki's toggle sets `data-theme` on the root element, and `rdoculous.js` draws each diagram again when it changes. A diagram Mermaid can't parse stays as its source, and Mermaid's error goes to the console.

#### Traps

- Browsers load an ES module only from a web server, so a site opened from files shows its math and leaves its diagrams as source (checked 2026-12-12 in Chrome 143).
- MathJax loads its font from `mathjax-tex-font/`, beside its script, and Mermaid imports its chunks by name from beside its module, so a library's folder moves whole.
- No test runs `rdoculous.js`, since no browser is part of the gate. The tests read what RDoculous writes: the marks, the attribute, and the files the script names. Look at a built page with math and a diagram, in both themes, after a change to the script or a move of a library.

### Why the page is sanitized afterward

GitHub keeps some raw HTML, such as `<details>` and `<picture>`, and removes the rest. commonmarker 3.0.1 has no tag filter (#51, checked 2026-12-12), so RDoculous renders raw HTML as written, and then html-pipeline sanitizes the whole page in one pass, which also leads each URL in a raw tag that starts with `/` from the page, as `RootLinks` leads RDoc's.

- **The allowlist is html-pipeline's.** GitHub's list isn't public; html-pipeline began as GitHub's pipeline, so its list is the nearest public one. RDoculous depends on the gem for it rather than copy it, and adds what commonmarker writes for alerts, footnotes, math, task lists, and heading anchors.
- **selma applies it.** sanitize, on Nokogiri, was the other engine that takes html-pipeline's list, and Nokogiri doesn't build its libxml2 on macOS without `xz`.
- **The page keeps only commonmarker's classes, the classes that color a block of code, and the task list's checkboxes,** since a class in raw HTML would restyle the page with the theme's rules, and the allowlist's `<input>` would otherwise let a project put a field on the page. The ids and names of raw HTML get the prefix too.

### Traps

- An id in raw HTML that starts with `user-content-`, or looks like a footnote's (`fn-1`), stays as written, since RDoculous can't tell it from one commonmarker wrote.
- html-pipeline caps the sanitizer's memory at 5 MB for a page (#62).
- selma 0.5.4 removes a relative URL without a slash, such as `chart.png` (#56), so RDoculous writes `./` before it first. A URL that is only a query, such as `?plain=1`, loses its URL.
- html-pipeline 3.2.4 warns as it loads, which fails the tests, so `allowlist.rb` loads it with warnings off.

## A file RDoc can't parse is left out

A project's old releases hold files that today's parsers can't read, such as a signature that RBS can't parse, and a release can't change. RDoc stops at the first file whose parser raises, so such a project could never build its site. RDoculous leaves the file out of that version's docs, prints a line with its path, and builds the rest.

- **The rescue wraps the parser's scan,** so RDoc doesn't print its note about the file's syntax.
- **The report leaves RDoc through its store,** which lasts one run, because RDoc's options can't carry the stream and the version's label.

### Traps

- RDoculous's `Error` must pass the rescue: a build that left out a file whose `:include:` leads outside the version would publish the rest.
- RDoc passes RBS the text without a file name, so RBS calls the file `a.rbs` in its message; RDoculous drops that name, since the report gives the path.

## HTML that selma can't read stops the build

RDoculous reads raw HTML with selma, which wraps lol-html: the sanitizer, the link check, and the titles of pages all go through it. lol-html stops on HTML whose meaning depends on how a browser reads it, such as a `<script>` after an open `<frameset>`, and selma raises a `RuntimeError` whose message starts with `ParsingAmbiguity(`. A build that meets such HTML stops with a one-line message, and a project fixes the HTML.

- **Reading the HTML is out of reach.** lol-html has a setting that reads such HTML anyway (`with_strict(false)` in lol_html 3.0.1), and selma 0.5.4 never sets it (checked 2026-12-15 in both sources). Reading the HTML would take a change in selma or another parser, and Nokogiri, the other engine that takes html-pipeline's allowlist, doesn't build its libxml2 on macOS without `xz`.
- **One class matches selma's message.** selma raises a plain `RuntimeError` for the ambiguity, so `HtmlPage::Ambiguity` is the one place that reads its message, and it turns the match into an `Error`. A test gives selma the HTML and checks the match, so a selma that rewords the message fails the tests, rather than letting a backtrace through.
- **Each caller gives the guard where its HTML came from,** since the guard can't know. A Markdown page's HTML is read for the links of each raw tag and by the sanitizer, and the sanitizer reads it again when another page links to one of its headings, while that other page renders. So the guard is `GitHubMarkdown::Origin`'s, the file's converter and path, and the message gives the path of the file whose HTML it is, whichever page asked.
- **A Ruby comment's message gives the page, not the file.** RDoc's formatter has the page's path when it reaches raw HTML, and a class can be documented in several files, so the comment's file would have to be carried through `LinkNotes` and `RawLinks` for this one case.
- **RDoc hides the `Error`, and `Theme::Factory#run` finds it.** RDoc rescues every fault raised while it writes a page and raises an `RDoc::Error`, with the fault as its cause. The command line reports only an `Error` of RDoculous's, so the factory, which runs RDoc's generation, raises the cause in its place. A fault that isn't an `Error` of RDoculous's keeps RDoc's error and its backtrace, since the backtrace is what a maintainer needs for a fault no one expected. The message gets the version's label, because a comment's page path, such as `A.html`, is the same in every version.

### Traps

- Any code that hands raw HTML to selma, or to html-pipeline, which runs selma, must go through `HtmlPage::Ambiguity.guard`. A call outside it stops the build with RDoc's backtrace for a project's HTML.
- `PageNotes#html` has no guard, because the readers before it, `RawLinks` for a comment and the sanitizer for a page, already stopped the build on the same text. A reader of HTML that comes from somewhere else needs one.

## The theme

RDoculous's theme, `Theme`, is RDoc's Aliki theme with RDoculous's partials rendered through RDoc's hooks.

- **A factory carries the switcher.** RDoc makes a run's generator with only its store and options, so `Theme::Factory` stands in for the generator's class and passes each version's switcher to the theme it makes.
- **Partials, not copies of templates.** Aliki's templates stay Aliki's, so each move of the RDoc pin brings their fixes. The one copy is the list of classes and modules, `_sidebar_classes.rhtml`, which is Aliki's partial with its `open` attribute made conditional, because Aliki opens that list on every page and its template has no hook to close it. RDoc is under the Ruby license or GPL-2.0, and its `LEGAL.rdoc` says that Stan Lo wrote Aliki and that Aliki is under the MIT license, so the copy's SPDX header has MIT as its license and Stan Lo as its copyright holder. `REUSE.toml`'s table for every file has the `aggregate` precedence, so REUSE adds setdef's copyright and MIT-0, for the changes, to the header's. A test renders both templates and fails when Aliki's markup moves.
- **The style sheet and the script go in through RDoc's options and a partial,** since RDoc renders Aliki's page head without a hook. A project's `style-sheet` follows RDoculous's.
- **Aliki's license notice goes beside Aliki's files.** RDoc says Aliki is under the MIT license (RDoc's `LEGAL.rdoc`), whose condition is that its notice accompany copies of the files, and RDoc copies the files into `css/` and `js/` of each run's folder with no notice. `Theme` writes `aliki-license.txt` into each such folder, so a copy of a version's folder, such as `latest/`, keeps the notice, as a single copy in the site's root would not. The files carry no copyright line, so the notice quotes what `LEGAL.rdoc` says and gives the license's text without one. A test fails when a move of RDoc's pin changes that sentence.

### The switcher

The switcher is a `<details>` element right after Aliki's header, so a reader can open it and follow a link without JavaScript, and a crawler reads the list. Aliki's script shows the sidebar, and a switcher inside the header would need a copy of Aliki's header. Every version's pages are built on every build, so each switcher lists every version, and a new release reaches every version without a script.

A site with one version has nothing to choose, so its pages have no switcher. The room the header makes for a switcher is set by `:has` selectors, rather than by a class `Theme` puts on the page, which would be a second record of whether there is a switcher.

On a phone, 479 pixels wide or narrower, the header gets a second row for the switcher, and the title wraps rather than shrink to a few letters. Aliki sizes its sidebar and scroll margins from its header's height, so `rdoculous.css` repeats Aliki's 64 pixels, and a test fails when Aliki's value moves. The breakpoint is below 480 pixels so a phone in landscape keeps one row, and no rule reads the screen's height, because an open keyboard shortens it.

### The sidebar

Aliki renders the sidebar on every page, and a page's title takes a walk of its document, so the theme builds a run's sidebar once. The sidebar and the folders' indexes list different pages: the sidebar leaves out the pages that `hide` covers, and the indexes list every page, so a link to the index of a hidden folder still leads somewhere. No folder's or group's title in the sidebar is a link, so a reader opens or closes each list in the sidebar by clicking its title, as a section's. A group's pages can come from several folders, as the pages of `app_*` in a section of `demos/**` do, so a group has no index. If a folder's title linked to its index, clicking it would follow the link, and clicking the group's title beside it would open its list. The folders' indexes stay for links from other pages and sites. A title sits inside the link to its page, and HTML doesn't allow a link inside a link, so headings render their links as plain labels there.

The sidebar's sections are folders. A section's folder is rooted at the whole folder names in its pattern before the first wildcard, so the folders inside a section keep their paths from the version's root, the paths that a path call matches. Every file a pattern covers is inside those folders, since `File.fnmatch?` matches the text before the first wildcard as written.

- **A section without a pattern is a different kind of section,** `CatchAllSection`, and so is the automatic Pages section, so no section asks whether it has a pattern. It takes the pages that no section with a pattern takes, wherever the settings list it.
- **A group is a section inside a section.** It lists the pages its pattern covers, takes its title from that pattern, and applies the calls inside it, all as a section does, so it is a `Section`, and `SectionSetting::Group` reads a group's node as `SectionSetting` reads a section's, but for the folder of its calls. A group's pattern is a path from its section's folder, so a maintainer doesn't write that folder again in each group, and `SectionSetting` joins the folder to the pattern as it reads the group. A group's `PathPattern` is then a path from the repository's root, as a section's is, so `Holders` matches it against the paths it matches a section's against, and the folders inside a group keep their paths from the root too. A path call's pattern inside a section or a group is a path from the section's folder too, for the same reason, and `SectionSetting` joins the folder to it as it reads the call, so a `PathCall` matches the path from the root that an `AnchorText` has. RDoculous reads a group's calls from its section's folder, not the group's own, so in a section of `examples/**` a maintainer writes `widgets/gauge` for `examples/widgets/gauge` in a group of `widgets/**`, as in its pattern; that folder is all `SectionSetting::Group` changes. A regular expression matches anchor text, not a path, so a `RegexCall` stays as written. `Holders` gives each page to the first section or group whose pattern covers it, so the two agree on what "first" means. A section's groups take the pages they hold out of its folder, and the sidebar lists the groups before the section's other pages and folders.
- **A section's naming names its folders and pages.** RDoculous chooses a section's `Naming`, `Naming::Pages` or `Naming::Files`, by the section's mode and gives it the calls in scope, so a folder asks its naming for each anchor text and hands that naming to the folders inside it, and a second mode is a second class rather than a branch in `Folder`. A group takes its section's mode, since a group is a folder of its section's tree, and its naming has the calls inside the group as well as the section's. A title that a section or group takes from its pattern is humanized in either mode, since it is a title, not a file's name. In files mode RDoculous applies a call's regular expression to the name as written and doesn't humanize the result, so the anchor text is still a name a reader can find in the repository.
- **dry-inflector humanizes a name,** in a folder's anchor text and in the title a section or group takes from its pattern. Checked 2026-12-12 with dry-inflector 1.3.1 on Ruby 4.1.0-preview2 (macOS, arm64): `require "dry/inflector"` loads 6 files, with no dependencies or C extensions. ActiveSupport's inflector loads 31 files from three gems, and its gem would add 11 gems to the app, two of which compile C extensions on each platform.
- **A regular expression reads a heading's text, not its HTML.** RDoc writes a heading's formatting, such as `<code>`, into a page's title, and a pattern written against the text a reader sees would miss it or break a tag. So a call rewrites the title's plain text, which selma reads from the title's HTML as a browser does, and the sidebar shows the result escaped, without formatting; a title that no call changes keeps its formatting.
- **A section's file types give its source files pages.** `Sources` reads from each version the files whose types are in the `with-files` of the section that holds them, and RDoc parses each with `Listing`, which the part a run renders chooses by the same `Sections`, so the files a build reads and the files that get a listing can't disagree. A file of the reference, a Ruby file in `lib/` or a signature in `sig/`, goes through RDoc's parser and `Listing` when its type is in the `with-files` of the section that holds it. RDoc keeps one file for each path, writes a page only of a file whose parser is a text parser, and reads a file's classes into the reference only with RDoc's parsers, so `Listing::Choice` hands `Listing` the parser RDoc chose for the file, and `Listing` runs that parser before it gives the file its page. The page and the classes' pages then come from one file in RDoc's store, in the run that writes both. A Markdown or RDoc file stays a page too: `Listing::Choice` comes before `GitHubMarkdown::Choice` and RDoc's parsers, so a guide in a section whose types include `md` would otherwise get a listing of its markup in place of its page. Only a Ruby file's listing shows a leading comment: RDoculous reads comments with Prism, which reads much JavaScript and shell as Ruby.
- **RDoculous builds a page of each Markdown and RDoc file that a section's pattern covers,** wherever the file is, beside those at the root and in `doc/` and `docs/`, so a section lists each page in the folders a maintainer points it at. `Sources` asks `Sections` whether the sections select a file, as it asks `MainPage`, and `Sections` asks the section that holds the file, since what a section brings into a build depends on its kind. A `Section` selects the Markdown and RDoc files it covers and the files of its types. A `CatchAllSection` holds every file that no section's pattern covers, and if it selected each Markdown file it holds, a build would publish a version's test fixtures and vendored gems. So it selects the files of its types, and asks its groups about the rest, as `Sections` asks its sections: the group that holds a file selects it when it is Markdown or RDoc, since a maintainer writes a group's pattern for the folders it lists, as a section's. A group in a section with a pattern lists only the section's pages, so it brings nothing into a build that its section doesn't.
- **A source file's page takes its anchor text from its file's name.** A source file's page has the file's name, in code, as its first heading, which reads as a file in a sidebar that lists a website's pages. So `TextFiles` makes the page of each file whose type is in the `with-files` of the section that holds it a `SourcePage`, whose anchor text is the file's name without its extension, humanized as a folder's name is, and no page asks whether it shows a listing. `Naming::Files` names every page by its file's name, so it never reads a page's anchor text.
- **On a page of a section in files mode, the other sections are closed.** A reader browses such a section's files as in an editor, so on a page that it lists, `Contents` opens that section and closes every other section that links to other pages, the list of classes and modules included. On every other page, every section is open, the class pages included, where Aliki closes its list of pages. Each mode's `Naming` answers whether `Contents` closes the other sections on a page in it, as it answers how to name a folder, so `Contents` never asks which mode a folder has. A section holds the page when its folder or one of its groups lists it, so on a page that `hide` covers, every section is open, as on a page outside every section. Aliki's sections that link only to places on a class's page are never closed, since a class's page is in no section.

### Traps

- Aliki's partials share one binding per page, so a local set in one partial is visible in the next; RDoculous's partials use names Aliki's don't.
- RDoc joins a partial's name to Aliki's folder with `Pathname#+`, so RDoculous passes its partials by full path.
- Naming `RDoc::Generator::Aliki` before `rdoc/rdoc` loads makes Ruby warn of a circular require, which fails the tests.

## Examples are pages of the docs

A project's examples are pages of their version like any other, each at its path, such as `examples/cart/app_rb.html`, where a project's Markdown link to it leads. RDoc builds a page's sidebar and its search from the store of the run that renders it, so the examples' pages come from the same run as the guides and the reference: a run over the examples alone would give their pages a sidebar without the guides, a search without the reference, and comments whose class names lead nowhere.

- **`examples/` is a folder like any other.** Without sections, RDoculous reads Markdown and RDoc files only at the root, in `doc/` and `docs/`, and at the main page's path, and leaves every other folder to a section's pattern, since projects keep their examples under other names too, such as `demos/`, and a maintainer writes the folder's name, whichever it is, in a section's pattern.
- **A Ruby example gets a page only as a section's source file,** when its type is in the `with-files` of the section that holds it, so its page is a `SourcePage`. That page comes from RDoculous's parser, `Listing`, because RDoc's Ruby parser would add the example's classes to the reference. `Sources` doesn't read an example's Ruby file that no section gives a page, so RDoc's Ruby parser never reads one either. `Listing::Choice` asks the part a run renders by the file's path in the version. RDoc's documented way to add a parser matches the file's absolute path in the temporary folder, where `lib/shop/examples/cart.rb` looks like `examples/cart.rb`, and registers the pattern for every run.
- **Every signature in `sig/` is a file of the reference,** whatever folder of `sig/` it is in, `sig/examples/` included. RDoculous can't tell a folder of signatures that a project publishes from one it keeps to itself, so a project leaves such a folder out with `exclude`, and RDoculous then doesn't write the folder's signatures into the folder RDoc reads.

### Which comment leads

RDoc keeps a comment only with the code below it, never with the file, so RDoculous finds an example's leading comment itself. Prism, the parser that Ruby and RDoc run, lists the comments as Ruby reads the source, so a line in a heredoc that starts with `#` is part of a string, and only Prism decides which lines are comments. Ripper would add a second grammar, and masking the lines of strings out of the source for a scan by patterns would leave two readings of what a comment is. RDoculous then matches line patterns against each run of comment lines to tell where it sits: before the code, apart from it, or above a class, a module, or a constant. RDoculous gives the comment the example's path in the version, since RDoc names that file in its warning about a directive.

RDoculous reads the file given in an `:include:` in that comment with RDoc's preprocessor, as RDoc's parsers read it on every other page, so it finds the file beside the example and then in the version's root, and `IncludedFiles` stops the build at a file outside the version.

## Pages RDoc doesn't write

Sites that projects published before RDoculous have pages at two paths RDoc doesn't write, and other sites link to them: the main page at its file's path, such as `README_md.html`, and an `index.html` in each folder of pages. The theme renders both through the same method Aliki renders every page with, so each has the switcher and the sidebar, and no HTML is edited.

A main page in a folder, such as `profile/README.md`, renders at two paths, `index.html` and `profile/README_md.html`, and one relative URL can't lead to the same file from both. So each page leads its links from the path it renders at. A `<base href>` on `index.html` would break the theme's links.

### Traps

- RDoc writes a dot in a folder's name as an underscore in its pages' path (`v1.0` becomes `v1_0`), so a folder's index takes its path from RDoc.
- Aliki takes a page's description from its first run of words that ends with a period and has neither a slash nor a colon, so an index's text is a sentence without a path.
- A tag in a raw HTML block on a main page in a folder leads its relative URLs from the root.
- RDoc gives the main page's file `index.html` as its path, so `Page` takes a page's path from its file's `http_url`, and the sidebar and a folder's index list the main page's file at its own page, such as `README_md.html`, as they list any other file. That path is the one the sidebar compares to find the page being read, so on `index.html` `Theme` compares the file's own page, and the sidebar marks the file's link and opens the folders that hold it, as on `README_md.html`.

## Where each version's docs sit

Each version's docs sit in a folder of the site, such as `trunk/` or `v1.2/`, or at the site's root, where RDoculous writes trunk's with `root trunk`, and the latest version's with `root latest`. A `SiteFolder` is that place: it gives a page's path from the root, and leads a page up to the root by the folder's depth. The switcher's links and the path to `libraries/` lead from a page to the root by the folder of the run that wrote the page, which the run's look carries, so no page assumes that its version is one folder down.

RDoculous reads the root setting as a `Root`, with a class for each value, so neither `Project` nor `Site` asks which value the settings file has. With `Root::FrontPage`, RDoculous writes trunk's docs in `trunk/` and the front page at the root. With `Root::TrunkDocs`, it writes trunk's docs at the root, where trunk's main page is the site's `index.html`, and writes no front page. With `Root::LatestDocs`, it writes trunk's docs in `trunk/`, and the latest version's docs at the root in place of `latest/`, and writes no front page. Each `Root` answers which folder holds trunk's docs, which holds the latest version's second set, and whether the root holds the front page.

- **RDoc writes into a folder that exists.** RDoc refuses an output folder that exists without its `created.rid` (RDoc 8.1.0's `RDoc::RDoc#setup_output_dir`), and the site's root exists before any version is written, so RDoculous passes `--force-output` to every run. Each folder that a run writes into is one that RDoculous made for the build, so RDoc's check would protect no person's files there. RDoc also writes `created.rid`, the times at which it wrote the folder, into each folder a run writes into, and `FlaglessOutput`, prepended to `RDoc::RDoc`, deletes it once RDoc has written the docs: with `--force-output`, no run reads it, and a reader has no use for it. It asks RDoc for the file's path, so a move of the pin that renames the file still deletes it.
- **The folders beside the docs at the root don't share a path with them.** The docs at the root, trunk's or the latest version's, could have a file or folder at `latest`, `libraries`, `trunk`, or a release's folder, such as `v1.0`: RDoc writes a dot in a page's path as an underscore, but RDoculous copies an image to the path its page gives, dot and all. RDoc, with `--force-output`, writes into a folder that exists and leaves what it holds there (RDoc 8.1.0's `RDoc::RDoc#setup_output_dir`), so a version's docs would mix with the files at the root, and `FileUtils.cp_r` copies a folder into a folder that exists rather than in its place (checked 2026-12-13 on Ruby 4.1.0-preview2, macOS). So `Site::Assembly` asks each part it writes, a version's docs, the latest version's second set, the front page, or `libraries/`, for its `SiteFolder`, writes the parts at the root first, and stops the build before it writes another part into a folder that the site already has. The order and the check follow from each part's folder, so neither branches on the root setting.

## Which releases the site has

A release is a tag whose name RubyGems reads as a version, and RDoculous orders releases as RubyGems orders versions, since a Ruby project's version is the version of its gem. `Release::Tag` holds what a tag's name says: the version, whether it is a prerelease, and its `MinorVersion`. Reading it doesn't take git, so `Releases` chooses among tags, and gives each chosen tag the folder of its docs, before any release reads a file. It makes a `Release` of each chosen tag only, in its folder, through a block from `Versions.of`, which has the git and the sources a release reads, so no release moves after it is made, and `Releases` never reads git. `Releases` also tells which release is latest, since it needs the latest release to place it; `Versions#latest` falls back to trunk when no release is.

- **A minor version's folder has its highest release, a prerelease or not,** so a minor version that has only prereleases has docs, and its release takes the folder once tagged.
- **The latest release is the highest release that isn't a prerelease,** as `gem install` chooses without `--prerelease`.
- **Two tags of equal versions,** such as `v1.0` and `v1.0.0`, are ordered by name, byte by byte, so the choice doesn't depend on the order in which git lists tags.

### Traps

- RubyGems drops trailing zeros from a version's canonical segments, so `1.0.0` has no minor segment, as `1` has none, and `0` has no segment at all. `MinorVersion` reads a missing segment as 0.
- RubyGems reads an empty string as the version 0, so `v` alone would pass for a release. RDoculous asks git only for the tags of `v` and at least one more character.
- `Gem::Version#segments` isn't in RBS's signatures of RubyGems, so Steep rejects a call to it; `canonical_segments` is there.

## The latest folder

`latest/` is a path that always leads to the latest version's docs, so a project's maintainers link to it once, from a website or README, and never edit the link when a release comes out. With `root latest`, the site's root is that path, in place of `latest/`. The latest version is the latest release, as [Which releases the site has](#which-releases-the-site-has) defines it, or trunk until a project has one, so a link to `latest/` works from the project's first build. `Versions#latest` is the one place RDoculous makes that choice, and every part that needs the latest version asks it, so no two parts can disagree on which version it is.

`latest/` is a second place for one version's docs, not a version of its own. A page there is the version's page, with the version's label in its switcher, so a reader always sees which release they read. RDoculous counts each version once, at its own folder: in the switcher, on the front page, and in the link check, where a second set of the same pages would only repeat the same links.

RDoculous makes `latest/` as a copy of the version's folder. A redirect page at `latest/index.html` would lead only `latest/` itself to the version's folder, and a reader who follows a deep link such as `latest/Cart.html` would reach a path with no page. A second build would repeat the version's RDoc runs to write the same pages. Both folders are one folder down from the root, and a page's links within the site are relative, which a browser resolves from the page's folder, so a copied page's links reach the same places from either folder.

When either folder is the site's root, a copy can't stand in for the version's folder. Trunk's docs sit at the root with `root trunk`, and trunk is the latest version until a project's first release: `latest/` is then inside the root, so `FileUtils.cp_r` raises an `ArgumentError` rather than copy the root into it (checked 2026-12-13 on Ruby 4.1.0-preview2, macOS), and a page one folder down from where RDoc wrote it would lead to the root one folder short. With `root latest`, the version's own folder is inside the root, and a page one folder up would lead one folder past the root. So RDoculous writes that version's docs again, into `latest/` or at the root, at the cost of the version's RDoc runs a second time. The second run doesn't report the files RDoc can't parse, since the version's own run reported them.

A minor version's folder has its highest release, a prerelease or not, so the latest release can lack a folder of its own: with `v1.5.0` and `v1.5.1.rc1`, `v1.5/` has 1.5.1.rc1's docs. Then the latest folder is that release's own folder, which `Releases` gives it as it makes the release, and RDoculous doesn't write a second set there. A copy of `v1.5/` would be the prerelease's docs, and a release written only as a second set, beside the versions, would be missing from the switcher, which lists each version at its own folder. Since `latest/` is then the release's folder, RDoculous counts it as a version, as it counts every version's folder.

## The front page

The front page is HTML that RDoculous writes, outside RDoc's templates, at the site's root, unless RDoculous writes a version's docs there for `root trunk` or `root latest`. It links the style sheets of the latest version's pages, in the order those pages link them, and a test compares the two. Aliki's layout assumes a header and a sidebar, so the front page's `<body>` has the class `rdoculous-front-page`, which browsers lay out as a block by the rules in `rdoculous.css`. A project's style sheet can rely on that class on a front page that RDoculous's own template renders.

A project whose docs sit inside its website gives the front page that website's header and footer with the `version-index` setting, the path of an ERB template. With a style sheet, a project can restyle the page but can't add markup, such as the website's navigation.

- **The template is read from the commit that `HEAD` points to,** as a style sheet is, and never from a release. The front page lists every version, so it has one template, and trunk's has the website's current header.
- **The template's Ruby runs in RDoculous's process,** with RDoculous's Ruby and gems. RDoculous loads no other file of the project and installs none of its bundle, so the template is the one file of a project whose Ruby runs, and the maintainers commit it, as they commit their settings.
- **The template has the locals that RDoculous's own template has,** `name`, `versions`, and `style_sheets`, so `lib/rdoculous/index.html.erb` is an example template. Each version also has its `semver` and `gem_version`, since a tag such as `v1.0.0-beta.1` is one version to SemVer and another, `1.0.0.pre.beta.1`, to RubyGems, and a website may show either.
- **An error in the template stops the build** with the template's path and line, as a fault in the settings file does, so a broken front page never reaches the output folder.

## The output folder is replaced whole

A build writes the site into a new folder beside the output folder, then swaps it into place, so a reader never sees half a build, and a failed build, or one that a signal stops before the swap, changes nothing. The old site leaves the output folder by a rename before RDoculous deletes it, since deleting it first would leave the output folder missing for the length of the deletion. RDoculous holds back the exception a signal raises until the swap ends, since one during a large site's deletion would leave that site half deleted. The cost is that a stopped build waits for the deletion, and a signal that Ruby can't hold back, such as SIGKILL, can still leave a folder named `.rdoculous-*` beside the output folder. The new folder gets the mode the user's umask gives, so a web server that runs as another user can read it.

### Which folders a build replaces

A build deletes the old site, so it replaces an output folder only when the folder is missing or empty, or when RDoculous built what it holds; otherwise `--output .` would delete the project. To tell, RDoculous keeps a record outside every site, `BuiltSites`, so a site contains only what its readers use. Each entry of the record is an output folder's real path and what RDoculous last wrote there, with nothing of the folder itself: a SHA-256 digest of its `SiteListing`, which lists each file's and folder's path inside the site, its type, and each file's size and modification time, at the precision `File::Stat` gives. A build replaces a folder that isn't empty when the record has an entry of its real path and the digest of its listing, or when it holds `.rdoculous-site`, the file in which an older RDoculous marked each folder it built. The site it writes has no such file, and RDoculous finds it in the record from then on.

- **What each system's `File` gives alike.** A folder's device, inode, and change time mean something different on each system: ext4 gives a folder made again at a path the inode of the one deleted there, and on Windows `File::Stat#ctime` is the folder's creation time, which NTFS can give back to a name made again, and which a rename leaves alone (checked 2026-12-15 with Ruby 4.1.0-preview2 on ext4, APFS, and NTFS). The listing rests only on paths, sizes, and modification times, which two listings of a site that nobody touched give alike on all three (checked the same day, from separate processes, after a rename into place).
- **It refuses a site that someone added to.** A folder made again and filled with a person's files has another listing, and so does a site to which someone added a file, such as a `CNAME`, or whose files someone changed. RDoculous refuses both, since it would otherwise delete a file it didn't write. A folder made again and left empty is replaced anyway.
- **The cost is a `File.lstat` of each file and folder of the site,** once when a build checks the old site, and once when it records the new one.
- **RDoculous records the site after the swap,** so the record lists the site as a reader finds it. A record that RDoculous can't write fails the build with the new site in place and unrecorded, so the next build refuses it: the safe side.
- **The record is one user's, on one computer.** A site built for another user, on another computer, in a container whose home folder doesn't last, or put back from a backup that changed its files' times, has no matching entry, so the build stops at it.
- **The record is in RDoculous's state folder.** `StateFolder` follows the convention that etcetera's `choose_app_strategy` gives command-line programs: on Linux and macOS, the XDG Base Directory Specification's state folder, and on Windows, whose convention has no state folder, the data folder. `choose_native_strategy` would follow Apple's convention on macOS, which etcetera describes as the convention of apps with windows, and which has no state folder either.
- **`exe/rdoculous` builds the record and gives it to `CommandLine`,** so each test gives one in a temporary folder, and no test writes into the state folder of the computer it runs on. `rake site` runs `exe/rdoculous`, so it sets `XDG_STATE_HOME` and `APPDATA` to a temporary folder.
- **`RecordFile` ends each path and each digest with a NUL,** the one byte no path can contain, so the record keeps a path with any other byte, a line break or bytes that aren't UTF-8 included. RDoculous compares a recorded path with a folder's real path as bytes, and never opens it. `RecordFile` alone reaches the disk, and turns a system error into RDoculous's `Error`, so `BuiltSites` reads only as the record's rule.
- **Two builds at once** can each write the record without the other's entry. The folder that lost its entry is then refused at the next build, never deleted.

## Settings

A project's settings come from the checkout, before any version builds, so a wrong file stops the build first, and every version gets the same settings.

`rdoculous.schema.kdl` is the one description of the settings file, and RDoculous checks the file against it at run time, so what a release publishes as its schema is what it enforces. Neither ferro-kdl nor kdl-rb reads KDL Schema, and none of the implementations that kdl-org/kdl's README lists is a Ruby one that does (checked 2026-12-12), so `Schema` reads the rules RDoculous's settings need, and fails loudly at load on any other. A test fails when the schema file uses a rule `Schema` doesn't read.

- **A style sheet and the front page's template are checked against the commit that HEAD points to,** or the folder of a project that git can't read, by the rules trunk reads every file by, which keeps the path inside the project, and each build reads it from that commit, so a change that isn't committed never reaches the site. KDL Schema describes a file's shape, not the project it's read in, so this check sits outside the schema.
- **A main page is read from each version,** because each version takes its main page from its files, and a version without the file keeps its README. So a misspelled path builds every version with its README, silently.
- **A pattern of paths covers a file as a `.gitignore` pattern does,** by the file's path or the path of any folder it is in. `File.fnmatch?` lets a trailing `**` match one level only (checked 2026-12-12 on Ruby 4.1.0-preview2, `docs/**` matches `docs/a.md` and not `docs/a/b.md`), so matching the path alone would keep files two or more folders down in the site.
- **`exclude` leaves a file out of the copies too,** not only out of the pages, so a page that links to an excluded image doesn't publish it.
- **Faults give lines,** counted in bytes, since ferro-kdl gives byte offsets and counting characters would misplace a fault after a multibyte character.

## The link check

Unless a project's settings file has `check-links #false`, the build checks the links in the project's pages and comments before it swaps the folder into place, so a broken link leaves the output folder as it was. Each run of RDoc notes, in its store, the links and anchors of the pages it writes while it writes them, and the check reads those notes once every version is written. Reading the finished pages again costs more than it finds: for setdef/RatatuiRuby's 4,274 pages (checked 2026-12-12 at RDoculous 609e3fb, Linux), the build took about a minute, reading and scanning the pages 23 to 25 seconds more, and checking their 1,399,803 links 16 to 17 seconds. RDoculous's page list, Aliki's sidebar, and the version switcher wrote most of those links, and each of the 267 broken ones was a link in a page's markup.

- **A link in RDoc's markup is noted as RDoc writes it.** RDoc writes each link through `gen_url`, after RDoculous's other prepends have led its URL from the page, so the URL in the note is the URL on the page. RDoculous notes raw HTML through `accept_raw`, and a heading's id through `deduplicate_heading_id`, which has numbered a repeated heading by then.
- **A Markdown page is noted from the HTML RDoculous renders for it,** after the sanitizer, so the notes have the ids the sanitizer prefixed, the ids of footnotes, and each link as it leads.
- **A class page's ids come from the store.** RDoc writes them in Aliki's class template, which has no hook, so `ClassAnchors` lists what the template writes: the class's heading, each section's, its constants', attributes', and methods', and a method's source when RDoc has it. A test compares the list with the page RDoc writes.
- **The templates' links go unchecked,** such as the sidebar's, the switcher's, and a folder index's, and so do RDoc's cross-references, which RDoc writes only to a page it has, and the ids that appear only in Aliki's templates, such as the search field's. A test reads every page of a built site, so a broken link in a template fails RDoculous's tests, never a project's build.

`HtmlPage::Tag` reads tags with selma, as the sanitizer does, so it reads them as a browser does, and never takes the text of a comment, a script, or a `<textarea>` for a tag. The one text it does read is a `<noscript>`'s: selma reads what a `<noscript>` holds as text, as a browser with scripting on does, but a visitor whose browser has scripting off sees its links, so `Tag::Noscripts` collects that text and `Reader` reads it as HTML again. A `<noscript>` in a Markdown page never gets that far, since the sanitizer removes it.

A link off the site is skipped, so the check never makes a network request. The check and the copy of linked files read a URL the same way, so they agree on where it leads.

### Traps

- **A new Aliki can change a class page's ids.** The test that compares `ClassAnchors` with a built page lists the ids that only the templates give, so it fails on an id that `ClassAnchors` doesn't list.
- **The notes list each page's path in its version, and the check puts the version's folder in front of it.** A page at `index.html` in the docs of `v1.2` is `v1.2/index.html` to the check.
- **A page that no run noted has no anchors.** A link to it with a fragment other than an empty one or `top`, such as a link to an id on a folder's index, leads nowhere.

## What it doesn't do

- It keeps nothing between builds but its record of the sites it built, so every build rebuilds every version, and a new RDoculous reaches them all.
- A broken link in a release's docs fails every build of a project that checks links.
- The sidebar orders pages by their files' paths, not their titles.
- It draws no diagram that asks for Mermaid's ELK layout, and no diagram on a site opened from files.
- A listing colors only Ruby.
- A link to a source file never leads to the page of a class the file defines. A guide links a class's page by the page's path, such as `Shop/Cart.html`.
- The search is Aliki's, which finds only a run's classes, modules, constants, and methods: a reader finds the guides, the examples, and a section's source files in the sidebar.
- It doesn't build a page of a Markdown or RDoc file outside the root, `doc/`, and `docs/` unless a section's pattern, or a group's in a section without one, covers it, or of a file of another type, Ruby included, unless the section that holds it has the type in `with-files`.
