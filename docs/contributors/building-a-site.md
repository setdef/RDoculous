# How RDoculous builds a site

This page is for people who change RDoculous's build. [README.md](../../README.md) says what a build does for its users.

## The pieces

A build has three layers:

- **The command line** (`CommandLine`, `Request`, `Help`) reads the arguments by `rdoculous.usage.kdl`, through ferro-usage_lib, which also writes `--help` from the same spec. No option is declared twice, so the spec, the help, and the parser can't drift apart.
- **The domain** works out what a site holds. A `Project` has versions: one `Trunk` and a `Release` for the newest patch tag of each minor version, the newest of which is its latest release. Each version answers its site folder, its label, its files, by path, as `Sources` selects them, and any other of its files that a page links to. `Site` writes each version's docs and an `Index` into an `OutputFolder`, and a `Switcher` lists the versions for both. A project's `Settings` come from its settings file, which `Schema` checks, and when they opt in, `Pages` checks the links of the built site.
- **The adapters** reach outside the process. `Git` runs git with an array of arguments, `Blobs` reads `git cat-file --batch`, `Stage` writes a version's files into a temporary folder through `Copy`, and `Reference` has `Theme::Factory` run RDoc on that folder with `Theme`, RDoculous' changes to RDoc's Aliki theme, and `Example`, RDoculous' parser of a Ruby file in `examples/`, then copies the files the pages link to beside them.

## Why a version's files go through a temporary folder

RDoc reads files from disk, so every version, trunk included, is copied into a fresh folder that holds only the files `Sources` selects, written as plain files. Two traps make this the safe shape:

- A symbolic link in a project, committed or in the checkout, could point anywhere on the computer, and RDoc would publish what it points to. A release keeps only git's plain file modes (`100644`, `100755`), and trunk keeps only a file whose real path is the path git lists.
- RDoc loads every `.rbs` under its root's `sig/` folder for type signatures, whatever files it was given. In a folder of selected files only, it reads nothing else of the repository.

A release's files come from `git ls-tree` and `git cat-file`, never from `git archive`, because `git archive` leaves out every path a version's `.gitattributes` marks `export-ignore`, as a project may mark `doc/`.

### Why an include can't leave the folder

The folder doesn't keep RDoc in it. RDoc puts the text of the file given in an `:include:` directive into the page, and finds the file by joining the directive's path to the page's folder, then to its root, so `../../.ssh/id_ed25519` leads out of the folder. `IncludedFiles` prepends to `RDoc::Markup::PreProcess#find_include_file`, the one method through which RDoc finds an included file, for an RDoc page, a comment in Ruby, and a file that RDoc gives another parser because of a `markup:` line in its first three lines, and stops the build when the file RDoc found is outside the root.

- It checks the file RDoc found, not the directive's path, so it repeats none of RDoc's search. For a path that leads to no file, RDoc warns and includes an empty text, and so publishes nothing.
- It takes the root from the include path, where RDoc puts it last, after any folder that `--include` gives. A file RDoc finds in such a folder is outside the version's files too.
- The `Error` it raises goes up through RDoc's `parse_file`, which prints a note about checking the file's syntax before it raises the error again. A `throw` past RDoc would skip the note, but Steep types what `catch` returns as `untyped`, so nothing would check what reached the error.
- RDoc reads files in two more places, and neither leads out of the folder: the C parser reads a method's body from the file given in a `/* in file.c */` comment, whose name RDoc's pattern keeps to word characters and an extension, with no folder, and RD's `<<<` reads from an include path that RDoc never sets. RDoc doesn't read an `:include:` in a Markdown page or an RBS signature.

## How the files that pages link to reach the site

RDoc writes a link's or an image's URL as the page gives it, and copies only the files it reads into the docs, so `![A chart](../images/chart.png)` showed a broken image. GitHub resolves that URL from the page's file, and each page of RDoc's keeps its file's folder (`docs/guide.md` becomes `docs/guide_md.html`), so the URL leads to the same path on the site as in git. RDoculous copies the file to that path and never changes a URL.

- **Only the files a page uses.** `FileLinks` prepends to `RDoc::Markup::ToHtmlCrossref#gen_url`, through which RDoc writes every link's URL, and to `#handle_RDOCLINK`, the only method that reads an image's `rdoc-image:` source, and notes where each leads in a set that `LinkedFiles` adds to RDoc's store. A tag in a raw HTML block is the third way a URL reaches a page, as [the traps](#traps) say. RDoc makes a store for each run, so the set holds one version's files. After the run, `Reference` reads those paths from the version, and `Copy` writes them beside the pages. Copying folders by name, as devtools copied `doc/images/`, would publish unused images and drafts too, and would miss files elsewhere, such as the `LICENSES/*.txt` a README links to. RDoc's `--copy-files` copies a whole folder, or one file to the root, and takes its list before RDoc renders a page, so the list can't follow the pages' links.
- **The version's files, and nothing else.** A version reads a linked path with the rules it reads its other files by: a release from git's plain files, trunk from the plain files git lists. A URL that leads off the version, by a scheme, by `//`, or out of the root with `..`, leads to no file. RDoculous never reads the file where a URL leads on disk, so a link publishes only a file that the version holds.
- **A path from the root is led from the page first.** GitHub leads a path that starts with one slash, such as `/doc/images/chart.png`, from the root of the repository, and a browser leads it from the root of the server, where the site holds nothing of the version. `RootLinks` prepends to the same two methods and gives them the URL as a browser reads it from the page (`../../doc/images/chart.png` on `examples/cart/app_rb.html`), keeping the query and the fragment, so that RDoc writes a URL that works and every other module reads an ordinary relative URL. It is prepended last, so it runs first. Changing the URL before RDoc writes it is the one way, since RDoc's HTML is never edited afterward, and it keeps `Url`, which `Link` shares, reading a path from the root of the server as it is when a built site's links are checked.
- **RDoc's links to pages stay RDoc's.** RDoc sends a link to a Ruby, RDoc, or Markdown file to the page it names after the file (`app.rb` to `app_rb.html`), so `FileLink::PAGE` leaves those out, as `RDoc::Markup::ToHtml#gen_url` sends them. Copying a file to a page's path would publish a file the link doesn't reach. RDoculous changes one kind of these links, a link to a source file, as [the next section](#how-a-link-to-a-source-file-reaches-the-reference) says, so `FileLink::SOURCE` leaves out a signature in `sig/` too.
- **RDoc's files win.** `Copy` never writes over a file, so a project's `index.html` that a page links to stays out, and RDoc's main page stays.

### Traps

- `RootUrl` leaves `//` and a lone `/` as written: `//` leads to another host, and a lone `/` leads to the root, which is a folder, not a file to copy.
- `gen_url` gets the URL with RDoc's HTML escapes, as in `a&amp;b.png`, and an `rdoc-image:` source gets none. `FileLinks` reads the escapes back for the one and not the other, and `Url` reads the URL's percent escapes, as GitHub does for `my%20chart.png`.
- An `rdoc-image:` source ends at the first colon that no slash follows, as RDoc splits it from the image's alt text; `FileLinks::IMAGE` repeats that rule.
- A tag's URL is no link to RDoc: RDoc passes a raw HTML block through as it is, and `accept_raw` is the one method that sees it, so `RawLinks` prepends to it, reads the block's tags with `HtmlPage::Tag`, the scanner the link check uses, and notes each `src` and each link's `href` through `FileLinks`, by the same rules as any other URL. Only a Markdown HTML block reaches it: `HtmlBlocks`' blocks, and the ones Markdown's parser makes, are the only producers of `RDoc::Markup::Raw`, and RDoc escapes a tag in a paragraph as text. The URL stays as written, so `RootLinks` never reads it, and a link in a tag to a Ruby, RDoc, or Markdown file, or to a source file, is neither sent to a page nor copied, so it leads nowhere.
- A relative URL in a comment in `lib/` leads from the folder of its class's page, such as `Shop/` for `Shop::Cart`, as a browser reads it, not from the Ruby file's folder.

## How a link to a source file reaches the reference

RDoc doesn't write a page for a Ruby file in `lib/` or an RBS file in `sig/`: it documents the classes and modules in the file on their pages. A guide's link to `../lib/shop/cart.rb` works on GitHub, so `SourceLinks` prepends to `gen_url`, as `MainPageLinks` does for a link to the README, and gives RDoc the path to the page of the class or module that documents the file. It changes the URL before RDoc writes the link, never the HTML after.

- **The class whose name matches the path.** A file can hold several classes or none, and `rooibos/message.rb` holds both `Rooibos::Message` and `Rooibos::Message::Predicates`. By Ruby's convention for naming files, which RBS's `sig/` follows too, one class's name matches the path: `Shop::Cart` for `lib/shop/cart.rb`. `ClassPages` looks for that name among the classes and modules with a page, and then, nearest first, for the names that match the file's folders, so `lib/shop/version.rb`, which only adds a constant to `Shop`, leads to `Shop.html`. RDoc's record of the classes each file defines (`TopLevel#classes_or_modules`) lists `Rooibos`, `Rooibos::Message`, and `Rooibos::Message::Predicates` for that one file, in the order RDoc met them, with nothing that tells the file's class from the modules around it and the classes inside it.
- **Names without case or underscores.** A name with an acronym, such as `Shop::HTMLReceipt` for `html_receipt.rb`, has no underscore where the path has one, so `ClassPages.key` compares the two in lowercase without underscores.
- **No fragment.** A fragment of a link to a source file leads to lines of the file, as GitHub's `#L10` does, and the class's page doesn't have them.
- **Order of the prepends.** `FileLinks` reads every URL before `SourceLinks` changes it, so `lib/rdoculous.rb` prepends `SourceLinks` first. In the other order, `FileLinks` would note the class's page, `Shop/Cart.html`, as a file of the version to copy.

## How an image keeps its alt text

RDoc's Markdown parser writes `![A chart](chart.png)` into the paragraph's text as `rdoc-image:chart.png:A chart`, and RDoc's HTML formatter reads an `rdoc-image:` link only up to the first space, so it rendered the alt text `A` and the text `chart` after the image (RDoc 8.1.0, ruby/rdoc#1870). Only the parser has the alt text's end, and no form of RDoc's markup holds an image, outside a link's label, whose alt text holds a space, so the fix needs both sides:

- `MarkdownImage::Writing` prepends to the parser's `_Image` rule and writes such an image in braces, `{rdoc-image:chart.png:A chart}`, the form that ruby/rdoc#1878 proposes, so that the markup is what RDoc writes once a release has that fix, and the prepends can go when the RDoc pin moves to it. Inside a link's label, `[![A chart](chart.png)](app.rb)`, RDoc's inline parser keeps the inner braces as text, and the image renders whole.
- `MarkdownImage::Reading` prepends to `ToHtml#init_regexp_handlings` and adds a pattern for the braced form, under its own name, so that RDoc's handling of every other `rdoc-` link stays as it is. Its handler passes the image to RDoc's `handle_regexp_RDOCLINK`, so `FileLinks` still sees the image's source.
- `MarkdownImage::Heading` prepends to `Heading#plain_html`, which RDoculous's sidebar uses for a page's title, because RDoc reads a heading's image there by what follows its URL, which would keep the closing brace.
- The alt text is the plain text of the image's description, as the GFM spec recommends: `PlainText` reads the parser's markup with RDoc's inline parser and keeps the text, and `MarkdownImage` escapes each character the inline parser would read as markup again.

### Traps

- An alt text that holds a brace stays as RDoc writes it, cut at its first space: a brace would end the braced form early, and RDoc's inline parser reads an escaped brace back before the pattern sees it.
- RDoc's Markdown reads only the inline form of an image; `![A chart][chart]` is a `!` before a link.

## Why a file RDoc can't parse is left out

A project's old releases hold files that today's parsers can't read: RDoc 8.1.0 raises `RBS::ParsingError` on a signature that RBS 4.2 can't parse, such as RatatuiRuby's `sig/examples/app_all_events/model/event_entry.rbs` at v0.9.1, and RDoc stops the run at the first file whose parser raises. A release can't be changed, so a project that tags such a file could never build its site. `UnparseableFiles` leaves the file out of that version's docs, and the build goes on, so a reader of the other versions, and of the rest of that version, loses nothing. That file is under `sig/examples/`, which `Sources` leaves out, so a build never reaches it; a signature elsewhere that RBS can't parse is left out as described here.

- **At the parser's scan, not at `RDoc::RDoc#parse_file`.** `parse_file` rescues an error only to print a note about the file's syntax and raise it again, so a rescue around it would run after RDoc had printed that note, which adds nothing for the reader of the build. `UnparseableFiles` prepends to `RDoc::Parser.for`, as `Example::Choice` does, and extends each parser it gets with a `scan` that rescues, so RDoc prints nothing, and `parse_file` goes on to the next file.
- **RDoc's own way to forget a file.** `RDoc::Store#remove_file` is the call RDoc's live-reloading server makes when a file is deleted. It removes the file's page and the classes and modules the file recorded, and RDoc's documentation of it warns that it removes a class or module whole when another file reopens it. A parser that raises before it records anything, as RBS's does for a signature, leaves nothing to remove, and RDoc's Ruby parser, which recovers from a syntax error, raises nothing.
- **The report leaves RDoc through the store, as `FileLinks`' does.** The prepended `scan` notes the file and why in a hash that `LeftOutFiles` adds to RDoc's store, which holds one version's run. `Reference` reads it after the run and prints one line for each file on the stream it was given, which `Site` gives it, so a version's line follows its `building` line. A prepend that wrote to a stream itself would need RDoc's options to carry the stream and the version's label, and RDoc's options carry neither.
- **The path is the file's in the project.** RDoc gives the parser the temporary folder's absolute path and the path from the root, which is the path in the project, and `UnparseableFiles` reports the second.

### Traps

- RDoculous' own `Error` goes up past the rescue. `IncludedFiles` raises it from inside a parser's scan, and a build that left out the file with the include outside the version would publish the rest.
- RDoc's RBS parser reads the text without a file name, so RBS names the buffer `a.rbs` in its message. The line and column are the file's.
- The report is the first line of the error's message, which is all that RBS gives of the file's fault. Another parser's message may have more lines, which RDoc prints in its note only.

## Why RDoc runs in the same process

`Theme::Factory` builds `RDoc::Options` through RDoc's option parser and calls `RDoc::RDoc#document`, so the RDoc that RDoculous pins, with RDoculous' prepends to it, renders every version. Running the RDoc that a version's bundle locks, or the version's Rake tasks, would break on any version whose bundle no longer installs, and would render each version with different fixes. RDoc changes the current folder while it writes, so versions build one after another, never in threads.

## How the theme changes RDoc's pages

RDoculous changes what Aliki renders only through RDoc's hooks, and never edits a page after RDoc wrote it. A page RDoc wrote is output, and a change that searches it for a marker, such as Aliki's theme toggle, breaks silently when Aliki moves the marker. A change through RDoc's hooks fails loudly instead, because the tests render real pages with the RDoc that the `Gemfile` pins.

- **A generator of RDoculous' own.** `Theme` subclasses `RDoc::Generator::Aliki`. RDoc makes a run's generator by calling `new(store, options)` on `options.generator`, which is usually a class, and passes nothing else, so `Theme::Factory` sets `options.generator` to itself that carries the version's `Switcher` into the theme it makes. RDoc's `--format` would select only a class registered by name, with no way to carry the switcher.
- **Partials, not copies of templates.** RDoc renders each part of Aliki's page templates by name through `render`, and `Theme#render` renders RDoculous' partials, from `lib/rdoculous/theme/`, in their place: its switcher right after Aliki's header, and its list of pages instead of Aliki's. Aliki's templates, header included, stay Aliki's, so each move of the RDoc pin brings their fixes, and RDoculous copies nothing of RDoc, which is under the Ruby license or GPL-2.0.
- **A style sheet through RDoc's option.** RDoc's `--template-stylesheets` copies `rdoculous.css` into each version's docs and links it after Aliki's, on every page. A project's `style-sheet` goes through the same option, which appends to a list in the order given, so `Theme::Factory` puts its own style sheet first in the arguments and `Reference` puts the project's after it.

### Why the switcher follows the header

The switcher is a `<details>` element after `</header>`, fixed over the header's right end, as Aliki's own sidebar toggle is fixed over its left end. A reader opens it and follows a link with no JavaScript, and the list is in the HTML a crawler reads. The sidebar is no place for it: Aliki's templates mark the sidebar `hidden`, and Aliki's script shows it. Inside `<header>` it would need a copy of Aliki's header. Up to 1023 pixels wide, `rdoculous.css` gives the header a right padding as wide as the switcher, so the browser lays the header's items out clear of it, and cuts a version's label longer than that room short with an ellipsis.

On a phone (479 pixels or narrower), that room is too narrow: Aliki's title is the project's name and the version's label, and it showed as "sho…" at 360 pixels. The header gets a second row for the switcher instead, and the title wraps over up to three lines, which holds a 40-character name at 320 pixels. Aliki sizes its sidebar, the sidebar's toggle, and every anchor's scroll margin from `--layout-header-height`, so `rdoculous.css` grows that variable by the row and moves only the toggle, which it keeps in the first row. The stylesheet repeats Aliki's 64 pixels as the first row's height, and a test fails when Aliki's value moves. The breakpoint stops below 480 pixels so that a phone in landscape, whose screen is short, keeps one row, and no query reads the height, because an open keyboard shortens the page.

Every version's pages are rendered on every build, so the switcher holds the full list at build time, and a new release reaches every version's switcher with no script that fetches a list.

A site with one version has nothing to choose, so its pages have no switcher. Whether the versions offer a choice is a fact about them, so `Switcher` answers it, and `Theme` renders the switcher's partial to nothing when it doesn't. The room for the switcher (the header's right padding and the phone's second row) is for a page that has one, so the rules in `rdoculous.css` use `:has`, and the browser applies them only to a header that a switcher follows, or to a page that contains a switcher. If `Theme` also put a class on the page for the stylesheet, that class would be a second record of whether there is a switcher.

### Why the list of pages is built once

Aliki renders the sidebar on every page, class pages included. A page's title is its first heading, which takes a walk of the page's parsed document, so `Theme` makes the tree of `Folder`s and `Page`s once for a version and renders it, through `Contents`, with each page's path to the version's root and its current page. The main page is left out because RDoc renders it as the version's `index.html`, which the header's title links to.

A title sits inside the link to its page, and HTML doesn't allow a link inside a link, so the sidebar shows a heading's text without its links. `LinklessHtml` is RDoc's HTML formatter with each link written as its label, and `LinklessHtml::Heading` gives it to RDoc's headings, so `plain_html` is the one place that reads an image in a heading and the one place that drops a link. The change is to the formatter RDoc's hook names, never to the HTML afterward.

### Traps

- Aliki's partials share one binding per page, so a local a partial sets is visible to every partial after it, and RDoc names each partial's output variable after the file's name: RDoculous' partials use names Aliki's don't.
- `render` joins a partial's name to Aliki's template folder with `Pathname#+`, which keeps an absolute path whole, so RDoculous passes its partials by full path.
- Naming `RDoc::Generator::Aliki` before `rdoc/rdoc` has loaded makes Ruby warn of a circular require, which fails the tests; `theme.rb` requires it first.

## How an example becomes a page

An example is a page of RDoc's, like a guide in `doc/`, so RDoc renders it with Aliki's page template, the switcher, the sidebar, and the table of contents, as it renders every page. RDoc already renders a Markdown example as a page. A Ruby example needs a parser, because RDoc's Ruby parser would add the example's classes and methods to the project's reference and give the file no page.

- **A signature of an example is not a source.** A project's signatures for its examples, such as Rooibos's `sig/examples/verify_readme_usage/app.rbs`, hold the examples' classes, which would join the reference as the Ruby files' would. `Sources` leaves out every `.rbs` under `sig/examples/` before RDoc sees the file, so it neither parses it nor reads it for type signatures. The other choice, a parser that gives such a file no classes, as `Example` does for the Ruby files, would still parse every signature and warn of each one RDoc can't, as RatatuiRuby's old tags hold, with nothing in the reference to show for it. `Sources` takes `sig/examples/` at the root only, as it takes `examples/`, and a signature of `lib/examples.rb` or of `lib/shop/examples/cart.rb` stays.
- **A parser chosen by the file's path in the version.** RDoc chooses each file's parser in `RDoc::Parser.for`, the one place that has the file's path relative to the root, through its `RDoc::TopLevel`. `Example::Choice` prepends to it and chooses `Example` for a Ruby file in `examples/`. RDoc's documented way to add a parser, `parse_files_matching`, matches a pattern against the file's absolute path in the temporary folder, where `lib/shop/examples/cart.rb` can't be told from `examples/cart.rb`.
- **The page is one comment.** `Example` gives the file the comment that `ExamplePage` makes, whose document is the whole page: the file's name as its title, the leading comment, a `Source` heading, and the source as Ruby, which RDoc highlights. The comment's text is the leading comment alone, because Aliki takes a page's description, in its `<meta>` tags, from the text, not the document. `Example` subclasses `RDoc::Parser`, as RDoc's documentation of parsers asks, and includes `RDoc::Parser::Text`, the mark that RDoc checks to treat a file as a page.
- **The search finds examples and guides.** Aliki's search index lists only classes, modules, constants, and methods, so `Theme` adds an entry for each example, Markdown and Ruby, by its path, and for each guide in `doc/` and `docs/`, by its title. Aliki's search matches a plain query against an entry's `name` and shows its `full_name`, and `SearchEntry` gives both the same text. The path holds the name of each folder the example is in, which is what a reader of RatatuiRuby's or Rooibos's examples, such as `widget_barchart/app.rb`, searches for; a Ruby example's title is only its file's name. A guide's file name says less than its first heading, which is what a reader searches for, so the entry holds the heading's text as the sidebar shows it, without its formatting. A Markdown file at the project's root, such as `CHANGELOG.md`, is no guide here: it has no entry.

### Which comment leads

RDoc's Ruby parser keeps a comment only with the class, module, constant, or method below it, never with the file. An example's leading comment is the comment that a reader of the file takes as its introduction, and the examples of RatatuiRuby, Rooibos, and Fledge put it in three places: before the code, after the `require` lines and above the class that is the example, and, in a script with no class, after the `require` lines with a blank line under it. A comment that hugs a line of code, such as `# Disable experimental warnings` above the statement it explains, is about that line, so it doesn't lead, unless it's above a class, a module, or a constant, as RDoc would read it.

`LeadingComment` finds the runs of comment lines with the patterns in `RubyLine`, and `CommentBlock` holds the rules about one run, with the source before and after it.

### Traps

- `RDoc::Comment.parse` hands each `:include:` directive to the block it's given, which reads the file. `CommentBlock`'s block gives every file as empty, so an example's page shows only what the example's file holds.
- `RDoc::Comment.parse` takes the comment's file and first line, and prints them in its warning about a directive, such as a `:call-seq:` with no blank line after it. `CommentBlock` gives it the example's path and the line where the run starts, so that the warning leads its reader to the comment.
- RDoc cross-references a file's name in a heading's text, such as `app.rb`, and the link it makes sits inside the link that Aliki gives every heading. The title is the name in `<tt>`, which RDoc leaves as code.
- RDoc's Ruby parser leaves out a file's magic comments, such as `# frozen_string_literal: true`, before it reads comments, and so does `LeadingComment`, or a magic comment would lead every example.
- `RubyLine`'s patterns match lines, not Ruby, so a line inside a heredoc that starts with `#` reads as a comment. It can lead only where no comment before it leads, and only when it's unindented with a blank line after it or right above a line that starts a class, a module, or a constant. Prism, which RDoc's Ruby parser uses, would tell the two apart, at the cost of a second walk over the source's comments and the code to line them up with the source's lines.

## How the theme writes the pages RDoc doesn't

A site that devtools built has pages at two kinds of path that RDoc doesn't write: the main page at its file's path, such as `README_md.html`, and an `index.html` in each folder of pages. Other sites, such as a project's home page, link to them, so `Theme` writes them in `generate_file_files`, after Aliki's pages, by handing each to `generate_page`, the method through which Aliki renders the page of every Markdown and RDoc file. Each gets Aliki's page template, the switcher, and the sidebar, as any page does, and nothing edits HTML that RDoc wrote.

- **The main page twice.** RDoc renders the main page only as `index.html`: `RDoc::TopLevel#path` answers `index.html` for the file given with `--main`, and Aliki skips that file among the other pages. `MainPageCopy` gives `generate_page` the same file at `http_url`, the path it would have if it weren't the main page, and passes every other method to the file, so whatever Aliki's page template reads of a page, it reads of the main page's file. Its text is the file's, rendered from the copy's own path as RDoc renders any other file's page, so a relative link leads from where the file is. A page that sends the reader on to `index.html`, as devtools wrote later, would be HTML of RDoculous's own, outside Aliki's templates, with none of the README in it for a crawler that doesn't follow it.
- **A page with no file.** `FolderIndex` answers what Aliki's page template reads of a file (a path, a name, a text, and the text as HTML), and lists the folder's pages and folders from the `Folder` tree that the sidebar shows. It is made for every folder of that tree, so a folder the sidebar shows has an index, whichever of `doc/`, `docs/`, and `examples/` holds it. `Sources` is what limits the tree to those three folders. The sidebar links each folder's name to its index, with the path that `FolderIndex` writes the index at, so the link and the page can't disagree about the name RDoc gives a folder (`v1.0` is `v1_0`), and a test follows each folder link of a built page to a file. A `FolderIndex` stays out of RDoc's store, so the sidebar, the search, and `FileLinks` never see it. A Markdown file written into the temporary folder for each index would be a page that isn't among the version's files, RDoc would name it `index_md.html`, not `index.html`, and it could take the place of a project's own file.

### A main page in a folder

A main page at the root has its two pages in one folder, so every relative link leads to the same place from either. A main page in a folder, such as `profile/README.md`, doesn't: `index.html` is at the root of the version's docs and the copy is at `profile/README_md.html`, and one URL can't lead to the same file from both. The two pages are rendered differently, each from its own path:

- **The copy is rendered by RDoc's rule.** `MainPageCopy` renders the file's text from the copy's path, so `images/logo.png` leads from `profile/`, as it does on GitHub. RDoc renders the text of the main page once, from `index.html`, and the copy would share that HTML.
- **`index.html` resolves each URL from the file's folder.** `RootLinks`, which already leads a URL that starts with a slash from the page, takes the folder of the file RDoc is rendering (`@context`) when the page is `index.html`, and `FileUrl` puts the folder in front of each relative path, so `images/logo.png` becomes `profile/images/logo.png` and `../LICENSE.txt` becomes `profile/../LICENSE.txt`, which a browser leads to `LICENSE.txt` and which `Url` cleans as it cleans any path. It does this inside `gen_url` and `handle_RDOCLINK`, before every other module reads the URL, so `FileLinks` notes `profile/images/logo.png` as the file to copy and `MainPageLinks` finds a link from the file to itself.
- **Why not one rendering.** A `<base href>` on `index.html` would break the theme's links, which lead from the root. Rendering both pages from the root leaves the copy's relative links leading from the root, where the file isn't.

A tag in a raw HTML block stays as written, so on `index.html` its relative URLs lead from the root, not from the file's folder.

### Traps

- RDoc names a page's folders after its file's, with each dot made an underscore, so the page of `examples/v1.0/app.rb` is `examples/v1_0/app_rb.html`. `FolderIndex` asks RDoc for the path of the page of a file named `index` in the folder, so the index lands beside the folder's pages.
- Aliki takes a page's description, in its `<head>`, from its file's text: the first run of words with no slash or colon in it that ends with a period. A text without such a run leaves the description empty after the page's name, and a folder's path in the text would cut the description down to the folder's last name, so a `FolderIndex`'s text is a sentence with no path in it.
- `generate_page` makes the page it renders the current one, and the sidebar marks the page whose path matches. Neither an index nor the main page's copy is in the sidebar, so on them the sidebar shows every page unmarked and every folder closed.

## How the site's front page is styled

The front page, `index.html` at the site's root, is `Index`'s own HTML, outside RDoc's templates, so RDoc links nothing to it. `Index` links the style sheets that one version's pages link, in the same order: Aliki's `css/rdoc.css`, `rdoculous.css`, then a project's `style-sheet`. It links them in the folder of the version it marks as the latest release, or of trunk when the project has no release. Every version's folder already holds them, so the site holds one copy of each more than it needs for the page's sake, and a project's style sheet styles the front page as it styles every other page.

- **Where the paths come from.** RDoc 8.1.0's `_head.rhtml` links `css/rdoc.css`, then each of RDoc's `--template-stylesheets` by its file name, at the version's root. `Index` repeats that rule, and a test compares the front page's links with a page's.
- **Aliki's layout assumes a header and a sidebar.** `body` is a grid with areas for both, so `main` alone would sit beside an empty column under an empty row. The front page's `<body>` has the class `rdoculous-front-page`, and `rdoculous.css` lays it out as a block, so `main` centers itself as Aliki's rule for it says. A project's `style-sheet` reaches every page, so the class is also how its rules single out the front page, and it is part of what a project can rely on.

## Why the output folder is replaced whole

`OutputFolder` builds the site in a new folder beside the output folder, then renames it into place, so a reader never sees half a build, and a failed build changes nothing. A build that Ctrl-C stops is a failed one: Ruby raises `Interrupt` in the main thread, which unwinds through `OutputFolder#build`'s `ensure`, and `CommandLine` catches it, as it catches an `Error`, and exits with 130. A marker file, `.rdoculous-site`, tells a folder RDoculous built from one that holds a person's files; without it, `--output .` would delete the project. `Dir.mktmpdir` makes the new folder readable by its owner alone, so `OutputFolder` gives it the mode a new folder gets under the user's umask, for a web server that runs as another user.

## How a build reads a project's settings

`Project.at` reads `.config/rdoculous/config.kdl` from the checkout through `SettingsFile`, before any version builds, so a wrong file stops the build before it prints anything else, and every version gets the same settings: a release is read from its tag, but its settings never are.

`rdoculous.schema.kdl`, beside `rdoculous.usage.kdl`, is the one description of the file. `Schema` reads it at run time and checks the project's file against it, so what each release publishes as its schema is what that release enforces; checks written in Ruby beside a published schema could drift from it unseen.

- **Why RDoculous carries a reader of KDL Schema.** Neither ferro-kdl nor kdl-rb, the KDL libraries for Ruby, reads KDL Schema, and none of the implementations that kdl-org/kdl's README lists is a Ruby one that does (checked 2026-12-10). `Schema` reads only the rules the schema gives (a node's `max` and `value`, and a value's `min`, `max`, and `type`), and fails loudly, with a `KeyError` or `IndexError` at load time, on a node rule that lacks one. A test lists every rule in the schema file, so a rule added to the schema that `Schema` doesn't read fails the tests instead of checking nothing.
- **Strict where KDL Schema is.** Under KDL Schema, a node, a property, or a child node that the schema doesn't give is a fault, so `Schema` reports each one. It ignores type annotations, which the schema doesn't mention.
- **A style sheet is checked against the checkout.** `style-sheet` is the one setting whose value must lead to a file, so `StyleSheet` reads the path through `Trunk#read` after the schema's checks pass, which applies the rules trunk reads every file by: git lists the path as written, and its file is plain, reached through no symbolic link. That keeps the path inside the project and out of what git ignores, and `Project` hands RDoc the checkout's file itself, for every version, since every setting comes from the checkout. The path is compared as written, so `./doc/custom.css` is refused, as git lists no such path. The fault names the setting's line as the schema's do, but it isn't in the schema: KDL Schema describes the file's shape, not the project it is read in.
- **A main page is read from each version.** `main-page` isn't checked against the checkout, as `style-sheet` is, because a version takes its main page from its own files. `Project` gives each version a `MainPage`, which names the file, and `Documented#files` adds that file to the files `Sources` selects, since `Sources` selects by path alone and a main page can be anywhere. `MainPage` also gives RDoc its `--main`: the named file when the version has it, else the README. A release made before the project moved its main page has no file there and keeps its README, as trunk does without the file. The cost is that a misspelled path builds every version with its README and says nothing.
- **Lines, not offsets.** ferro-kdl gives each node, entry, and diagnostic a span of byte offsets into the text it read, so `Fault` counts the lines before the span's start in the text of the file. Counting characters would put a fault on the wrong line after a multibyte character.

## How a build checks links

When a project opts in, `Pages` reads every page of the finished site, in the folder that `OutputFolder` builds it in before it swaps that folder into place, and stops the build before the swap, so a broken link leaves the output folder as it was.

- **The built pages, not the Markdown.** A reader meets the HTML, so the check reads what RDoc wrote: links that RDoc rewrote, such as a README's `.md` links to `_md.html`, the links of RDoculous' theme and Aliki's, and the links and anchors in a page's raw HTML blocks. Reading the pages changes none of them, so it doesn't break the rule against rewriting RDoc's output. RDoc's hooks see only the links of a page's markup, and the anchors a page has, such as a method's `method-i-cart`, come from several of Aliki's templates; collecting them through hooks would repeat Aliki's choices of ids.
- **Why a scanner, not an HTML parser.** Ruby's standard library has no HTML parser, and Nokogiri has no precompiled gem for Windows on Arm (`aarch64-mingw-ucrt`), a platform RDoculous's lockfile lists (checked 2026-12-10, nokogiri 1.19.7). RDoc escapes every `<` in a page's text, so outside a comment, a script, and a style sheet, a `<` starts a tag, and `HtmlPage::Tag` reads tags and their attributes with patterns. A project's raw HTML that breaks HTML's syntax can fool the patterns, which an HTML parser would read as a browser does.
- **What counts.** A link with a scheme, or one from the server's root, leads off the site, which RDoculous can't see, so the check skips it and never makes a network request. A link that leads out of the site's folder reaches nothing the site holds. `Link` reads a URL through `Url`, as `FileLink` does inside RDoc's run, so the check and the copy of linked files agree on where each URL leads. A fragment that is empty or `top` reaches any page, as the HTML standard says; any other must match an `id`, or the `name` of a link, before or after its escapes are read.

## What it doesn't do

- It builds every version on every run, and keeps nothing between runs, so a move of RDoculous's pin rebuilds every version with the new RDoculous.
- It checks a link only within the site's folder, never on the web, and checks every version, so a broken link in a release's docs fails every build of a project that checks links.
- It makes no index page of a version's root, whose page is the README, and none of a folder that holds no page.
- The sidebar orders pages by their files' paths, not their titles, so a project orders them by naming its files.
