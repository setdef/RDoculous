<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How RDoculous builds a site

This page is for people who change how RDoculous builds a site. The doc comments in `sig/` say what each class does, and the tests say how the site behaves. This page says how the parts fit, why they have the shape they do, and where a change goes wrong.

## The shape of a build

A build reads the project's settings, works out which versions the site has and where each one's docs sit, runs RDoc for each version, checks the links and images, and only then puts the site into the output folder.

- **The command line** comes from one spec, `rdoculous.usage.kdl`, so that parsing and `--help` can't disagree.
- **The domain** works out what a site contains: a `Project`'s `Versions`, its `Settings`, and the `Site`.
- **The adapters** reach outside the process: to git or a folder for each version's files, and to RDoc for its pages.

Two rules hold everywhere RDoculous changes RDoc:

- **Each change to an RDoc class is a module prepended to it.** The project pins RDoc at an exact release, so a move of the pin that changes a method a module overrides fails the tests. The prepends are in one list, in `lib/rdoculous.rb`, because their order matters, and a file that prepended its module as it loaded would leave the order to Zeitwerk.
- **RDoculous never edits HTML that RDoc wrote.** A page is output, and a change that searches it for a marker breaks silently when RDoc moves the marker.

Code that RDoculous would delete if RDoc did the same is under MIT-0, so that RDoc can take it, and most of the rest is under the AGPL. Each file's header says which, because whoever copies a file has to see what they owe. When you add a file, ask which it is.

**What RDoc does stays.** Someone who moves from `rdoc` keeps all that it gave them, and RDoculous adds to it (#246). `DriftTest` builds a project with both, and fails when the site lacks a file that `rdoc` writes or a part of a page, or has them in another order. It lets any addition pass. The project uses what RDoc offers, so when you find something of RDoc's that it doesn't use, add that. A difference that has to stay goes to the page for people who switch, with its reason, before the test allows it.

## Running RDoc

RDoculous runs the RDoc it pins, in the same process, on every version. Running the RDoc that a version's bundle locks would break on any version whose bundle no longer installs, and would render each version with different fixes. RDoc changes the current folder while it writes, so versions build one after another, never in threads. [Gems build at once](#processes) because each has a process.

RDoc runs in a temporary folder that has every file of the version, a `Worktree`, as `rdoc` would run in a checkout of it. So RDoc does there what it does for `rdoc`: it finds the files that `.document` lists, that an `:include:` or an option gives, and the signatures in `sig/`, from which it takes the types of methods whichever files get docs. RDoculous doesn't look for any of these itself, and it adds the settings to RDoc's choice of files at one place, `VersionRun#gather_files`.

- **The files are plain files,** without symbolic links. RDoc would follow a link and publish whatever it leads to. In a folder without links, no code has to remember to check for one.
- **An `:include:` can still lead out of the folder,** as `../../.ssh/id_ed25519` does. So RDoculous stops the build when the file that RDoc found is outside. It checks the file, not the directive's path, since RDoc decides which file a path gives. `exclude` doesn't apply to an included file, as RDoc's `--exclude` doesn't: both say which files get docs.
- **RDoculous writes the files in parts,** and reads the next 500 only then, so that a large version doesn't have to fit in memory.
- **The folder lacks a file whose name the disk can't have,** as a checkout there does. Any other fault stops the build, or a full disk would take pages off a site without a word.
- **Outside Git, the copy costs time and disk** that running RDoc in the project's folder would save. For 20,000 files (156 MB), of which a `.document` lists two, reading, writing, and deleting them takes a processor 4 seconds, a build's memory goes from 80 to 115 MB, and the copy needs 156 MB (checked 2026-12-27 with Ruby 4.1.0 on macOS). In the project's folder, every place where RDoc reads or copies a file would need a check for links, and one that somebody forgets could publish a private file. In a repository, a version's files have to be written somewhere anyway.

Trap: RDoc 8.1.0's parser of `.rdoc` files gives its preprocessor the list of include folders, and not the run's options. So `IncludedFiles` can't ask the options for the run's folder, and takes the current one.

Every run is quiet, since RDoc would say that the site is in the hidden folder where a build writes it. So RDoculous ends a build with what RDoc prints at the end of a run, its counts, and on standard output, because a script can read the coverage from there. Such a script expects one figure, so RDoculous prints trunk's alone.

A person can ask for quiet too, in `RDOCOPT`, and a run can't tell that from RDoculous's `--quiet`. So `RDocOpt` has RDoc read the variable once, before the first run. RDoc then also says which of its options it doesn't know, once for all versions.

RDoc reads the variable as the start of whatever command line it parses. An option at the variable's end that lacks its value would then take the first of RDoculous's arguments, which the person never sees. So a run has `RDocOpt` read the variable alone, and then RDoculous's arguments with the variable taken out of the environment.

That first reading of the variable is also where a build stops at what RDoc refuses. It happens in the process that the person started, before anything is written, so they read the reason once, however many versions and gems the build has. RDoc exits at some options, such as `--help`, and a build that exited with it would report success without a site, so `RDocOpt::Refusal` turns the exit into an error too.

An option that a site can't follow is taken back after RDoc has read it, by what it set, and the variable's words are never searched for flags. RDoc lets a person shorten a flag or join short ones, and an option that a later RDoc adds has to reach RDoc without a change here.

In a git repository, the project's root can be a folder, so that each gem of a repository that holds several can have a site. `GitCheckout.at` finds that folder once, and git then runs there: it lists the folder's files alone, by their paths from it, in every version. So nothing else asks whether the root is the repository's.

A release's files come from `git ls-tree` and `git cat-file`, not `git archive`, which leaves out what `.gitattributes` marks `export-ignore`, as a project may mark `doc/`. Every read of a version's files takes its paths from one listing of the tree, since `HEAD` could move between two.

The tags come from `git for-each-ref`, not `git tag`. What `git tag` prints follows the user's configuration: with `column.ui` or `column.tag` set to `always`, it puts several tags on a line, also in a pipe (checked 2026-12-27 with git 2.54 on macOS), and a site lacked releases without a word.

### Which files get docs

A maintainer who moves from `rdoc` keeps docs of the same files (#173), so RDoc chooses them, through its `gather_files`. Its rules for `.document` files, skipped folders, and types of files then apply today and after a move of the pin.

- **RDoc chooses as the run starts,** in the [folder with the whole version](#running-rdoc), because it goes by the names, the folders, and the text of files, such as a `.document` or an editor's mode line. Following the same rules on the paths that git lists would be a second copy of them.
- **`exclude` in RDoc's options matches the path from the project's root.** RDoc matches the whole path on the computer, so `exclude: [tmp]` would leave out every file in Linux's temporary folder, and a site would depend on where someone keeps their clone. `RootedOptions` has the pattern match only after the project's root, and keeps the slash there, so that `/bin/` and `^lib` match, or don't, as with `rdoc`.
- **The settings come after RDoc's choice.** What a run renders is known only then, so `Choice` gives the run's options a `Docs` with RDoc's choice and the main page. `ChosenFiles` adds what the main page and the sections select, and then takes out what `exclude` covers.
- **The README has a page also when RDoc doesn't choose one,** because a site opens with it (#246), and `rdoc` opens with an empty page then.
- **The reference has the code of the files that RDoc chooses, and of no others.** So `with-files` gives an example a page and leaves its classes where `rdoc` has them, and it gives a test a page without adding the test's classes.

Traps:

- RDoc's parser of plain text takes every type that no other parser does, so a new kind of file in a repository gets a page unless the settings leave it out. RDoculous's settings do that for its docs site.
- RDoc tells an image from text by its bytes. An image in Git LFS is text in the commit, so it gets a page.

### A project's RDoc options

A maintainer who moves from `rdoc` keeps what `.rdoc_options` says (#222), so a run starts with the options that `rdoc` would start with in a checkout of the version, and RDoculous's arguments come after them, as on `rdoc`'s command line.

- **RDoc's loader reads the file,** so an option that a later RDoc adds works without a change here. The loader can't take a text. It reads the file in the current folder, so RDoculous gives it a `Worktree` with that file alone.
- **RDoc runs in the folder that holds the version's files,** because it finds the folders that some options give from the current one. Anywhere else, a release would get files of the checkout that nobody committed.
- **`RDocOptions::Overrides` has the options that a run has whatever the file says.** Everything else in the file reaches RDoc as it is.
- **A setting counts over the option for the same thing,** because the settings are for every version, and nobody can change the options in a release. Without the setting, the option counts over RDoculous's default, such as the README for the main page.
- **RDoc doesn't keep `page_dir`.** With it, RDoc takes the folder off a file's name, and then both the page's address and the name that a text links it by come from the short name. In RDoculous a file's name is its path from the project's root, on which the settings' patterns, the links, and the links to source rest. So `FolderOfPages` has RDoc read the folder and then takes the option away, `ShortAddress` takes the folder off the address alone, and `NamedPages` finds a page by either name. RDoc would read a folder outside the project, too, and `FolderOfPages` doesn't have it do so.
- **Options that RDoc can't read stop a build only when they're trunk's.** `rdoc` stops there too, and a site without the options could show what they hide. A release can't change, and its file can be one that RDoc once took and no longer does, such as one with a `!ruby/regexp` (RDoc 8.1.0, checked 2026-12-26), so it gets RDoc's defaults and a message.

Traps:

- RDoc 8.1.0 finds a theme's folder by `generator_name`, whatever generator the run has. In a file that RDoc's `--write-options` wrote as a Ruby object, the name is missing, and `rdoc` stops (checked 2026-12-26).
- RDoc 8.1.0 can't write Aliki's pages in ISO-8859-1, since they have characters that it lacks, such as U+1F50D, so `rdoc` stops there as well (checked 2026-12-26).
- RDoc 8.1.0 looks for a relative path in `static_path` in the output folder, and stops when it isn't there (checked 2026-12-26). So `RootedOptions` takes each path from the project's root, and leaves out one that the version doesn't have, which would stop the build of a release that can't change. RDoc copies the files as it writes the pages, when it has read all that it includes, and right before that `VersionRun` deletes from the worktree what the settings exclude.

### A project that git can't read

RDoc builds docs in any folder, so RDoculous does too. Without git, or outside a repository, the project is the folder, and its one version is trunk. `Checkout.at` makes that choice once, and everything else asks the checkout it gives, so another kind of project is another checkout.

- **RDoc runs in a copy of the folder,** as it does in one of a commit. `FolderListing` has the files that are the project's, and no other file gets into the copy.
- **A repository that git refuses is never read as a folder.** git exits with 128 both outside every repository and in one it refuses, such as one that another user owns, so only its message tells the two apart. RDoculous runs git with `LC_ALL=C` and matches `not a git repository (or any`, which git 2.53 on Linux and Windows and git 2.54 on macOS print (checked 2026-12-16). Any other failure stops the build.
- **The output folder is left out,** because it defaults to a folder inside the project, and a second build would read the first one's pages.
- **A symbolic link to a file outside the folder is left out,** since RDoc would follow it and publish that file. So is one to a hidden file inside it, unless both paths have the same hidden names, because another name doesn't say that the file can be private.
- **A link alone doesn't publish a hidden file,** since `.env` can be private, and nothing in a folder says which files are for others. In a repository, whoever committed a file chose that. So the files that can be private are the revision's to say (`doubtful`), and `PublishableFiles` is the one place that keeps them from a link. RDoc makes links of code in brackets, so nobody has to have meant the link. Anything new that copies files for a link asks `PublishableFiles#among`, and `#given` is for a path that someone wrote in an option or a setting.
- **A pattern that covers a hidden file doesn't publish it either,** unless it has the file's hidden names written out (`PathPattern#names?`, and `ChosenFiles` asks for it). Whoever writes `path="docs"` for their guides doesn't think of `docs/.draft.md`. The pattern that counts is that of the section that holds the file, as everywhere else, since RDoculous also takes from that section whether the file gets a page of its source. fnmatch doesn't say whether a name or a wildcard matched, so RDoculous looks for the name in the pattern's text as well. A name that braces divide, as in `.git{hub,lab}`, doesn't count. To know it, RDoculous would have to repeat how fnmatch reads braces, and the pattern can have both names whole.
- **What Git keeps in `.git` is left out.** It's there when only the `git` command is missing, and a remote's address in it can hold a password.

Traps:

- On Windows, a folder can have a short 8.3 name, such as `RUNNER~1`. `File.realpath` keeps it, and `Dir.glob` writes the long name, so comparing the two finds nothing unless both are long.

## Links

A Markdown page that shows `../images/chart.png` works on GitHub, and RDoc keeps each page in its file's folder, so the same URL works on the site when the image is at the same path. RDoculous therefore copies each file a page shows or links to to that path, instead of gathering them in a separate folder and changing the URLs to match. It copies only what pages use: copying folders by name would publish unused images and drafts, and miss files in other folders. A link leads to a file's page where there is one, but an image, and a URL in a comment's raw HTML, stay on the file, so a file with a page of source is copied for them too (`LinkedFiles`). RDoc's `--copy-files` can't do this, because it takes its list before any page renders.

One rule decides where a link to a file leads, in RDoc's markup and in Markdown alike: to the page that the run writes of the file, or else to a copy of the file. It never leads to the page of a class that the file defines, because on GitHub the same link leads to the file. RDoculous asks the run's store whether a page exists instead of judging by the file's type, since RDoc and the settings decide which files a run reads. RDoc's own rule would send links to pages that no run writes.

A link to a file or folder that the repository has outside the project's root leads to its address on the host, at the version's tag or commit, because nothing outside the root is on the site. `PlacedStore#destination` has the whole rule. RDoc's formatter asks it last, for links in RDoc's markup, and a Markdown page asks it for each link on the nodes of the parsed document, in raw HTML too. A page's Markdown file is made by the same formatter or from the same nodes, so nothing leads a link a second way.

- **git says whether the commit has the file,** since a build asks the network nothing. A link that isn't led stays as written, and the link check finds it like any other.
- **A folder's address has the form of a file's.** GitHub, GitLab.com, and Codeberg redirect it to the page of the folder (checked 2026-12-26). GitHub answers 404 for a submodule's, so a link to one isn't led.
- **An image isn't led,** because the address of an image on a host is a page about it. [The link check](#the-link-check) stops the build at it, with a message of its own when the image leads to another place in the repository. In a project that is a whole repository, no path leads to such a place.

GitHub leads a URL that starts with `/` from the root of the repository, and a browser from the root of the server, so on a Markdown page RDoculous leads such a URL from the page. The repository's root can be above the project's, and `Surroundings` has the way from one to the other. In RDoc's markup, such a URL leads from the project's root when the version has a file there that the settings don't exclude. Any other stays as RDoc writes it, because a project's docs can be a part of its website, and a comment can then link to the rest (#248).

Traps:

- **The order of the prepends to RDoc's link formatter.** A URL has to be led from the root before anything else reads it, and the file it leads to noted before it is sent to a page, or the page would be copied as a file.
- **RDoc writes a page's path as its URL,** so a browser takes a `?` or a `#` in a file's name for the end of the path (RDoc 8.1.0, checked 2026-12-27). A path needs the escapes of a URL in a link, and only there, since a page's file is at the path as it is, and code that looks for a page compares paths.
- **RDoc writes an image for a link whose URL ends with `.png` and the like,** so in RDoc's markup such a link isn't led to the host.
- **RDoc gives `gen_url` a URL escaped for HTML,** and writes what its `gen_url` gets unchanged. A module that sends a link elsewhere has to escape the URL, or a quote in a path ends the `href`.
- In a comment, a URL in a tag of raw HTML stays as written, so one that starts with `/` leads to the root of the server, also when the version has the file. In a Markdown file, such a URL follows the rules for the rest of the file: RDoculous leads the URLs of links, images, and raw HTML alike on the nodes of the parsed document, before the sanitizer.

## Markdown

A reader who knows a project from GitHub expects its Markdown files to read the same on the site, and RDoc's Markdown is another dialect. commonmarker 3, which wraps comrak, renders each `.md` and `.markdown` file, since it has the extensions GitHub documents beyond the GFM spec, such as alerts and math. Of those, the wrappers of cmark-gfm, commonmarker 0.23.12 and markly 0.19.0, have footnotes alone (#51, checked 2026-12-12). Comments and `.rdoc` files stay RDoc's: GitHub doesn't render the first, and renders the second with RDoc (github/markup's README, checked 2026-12-12). GitHub takes more endings for Markdown, such as `.mkd` and `.mdx` (github/markup's `markdown.rb`, checked 2026-12-30). RDoculous takes only the two that RDoc does, so that no other file changes from what `rdoc` shows.

RDoculous reads a Markdown file's bytes itself, with replacement characters where they aren't UTF-8. RDoc would leave the file out, and stopping the build would leave a release that has such a file without a site, since a release can't change.

Headings keep GitHub's ids, with GitHub's `user-content-` prefix, so no heading can take an id that a theme uses. commonmarker's nodes don't expose ids, so RDoculous takes them from a rendering of the page.

A footnote's ids, such as `fn-issue` for `[^issue]`, lack the prefix, since commonmarker's links to them do. RDoculous knows such an id by the element that has it, not by its look, so one in raw HTML or of a heading gets the prefix and stays apart (#265).

Before each heading is an empty `<a>` with the two ids that RDoc gives the heading, such as `set-up` and `label-Set+up`. So the links that RDoc makes in comments lead to the heading, and so do links on other sites to docs that `rdoc` built (#248).

- **The page has RDoc's ids, and RDoc's links stay as they are.** Changing the links would do nothing for other sites, and a module could change the link of `docs/guide.md@Set+up` only by editing the HTML that RDoc's formatter returns.
- **The newer id is the `<a>`'s `name`,** because a theme can have the same id, as Aliki has `table-of-contents`, and its style sheet and scripts look for ids. A browser takes an element with the id over one with the name, so in that case `rdoculous.js` is what scrolls to the heading.
- **RDoc reads each heading alone, from the Markdown that commonmarker writes of it.** In 337 Markdown files of gems, 8,126 of the 8,131 headings got the ids that RDoc gives them when it reads the whole file, in a tenth of the time (checked 2026-12-27 with RDoc 8.1.0 and commonmarker 3.0.1).

### Front matter

GitHub's file view shows YAML front matter as a table (checked 2026-12-17 on a file of setdef/CrossLint's ADRs and one of github/docs), though its Markdown API renders the same text as a thematic break and a heading. RDoculous follows the file view, because a page is listed by its first heading, and the sidebar would otherwise list every ADR by its `status` and `date`.

- **The YAML is read as a syntax tree, never built into objects,** so a project's front matter can't load a class or expand an alias, and a date shows as written.
- **Anything but one mapping shows as its text,** so that none of it is lost. How GitHub shows such front matter hasn't been checked.
- **comrak takes any block between two lines of `---` that opens a file for front matter,** a heading between two thematic breaks included (checked 2026-12-17 with commonmarker 3.0.1). How GitHub shows such a page hasn't been checked.

### Task lists

GitHub puts the checkbox of a task in a list with blank lines between its items inside the item's first paragraph (its Markdown API, checked 2026-12-27), so the box is on the text's line. commonmarker 3.0.1 writes it before the paragraph, where it takes a line of its own, and has no option to do otherwise. So RDoculous replaces such an item with a plain one and writes the checkbox into the paragraph. A style sheet could instead pull the paragraph up beside the box, but each theme and each project's style sheet would have to.

In every theme, a task's box is where the item's bullet would be. To select the box, each theme uses the class that GitHub gives it, `task-list-item-checkbox`, which commonmarker writes. CSS has no selector for the text before an element, so `:first-child` also matches the box in `Tick the <input type="checkbox" disabled> box`, and a theme that moved that box would cover the words. A box of raw HTML isn't a task, wherever it is in its item: GitHub's file view removes it (checked 2026-12-30), and RDoculous keeps it in the text.

In folio and kumiko, the box alone moves into the list's indent, so that a task's text and the items inside the task are indented as in any other item. The box stays in the line, so that the browser places it by the text's baseline. As a float, it was 3 to 5 pixels too high in a line with a footnote's number (checked 2026-12-27 in WebKit 27.2 and Chromium 160).

Trap: the space after the box is part of the item's text, so no rule can select it, and its width depends on the font. The box's right margin is narrower by the width that the space has in the theme's font. When a theme gets another font, measure its space, or a task's first line starts apart from the others.

### Colors of code

Blocks of Ruby go through RDoc's colorizer, which reads Prism's tokens. It follows the Ruby that RDoculous runs, where a grammar written for a text editor misreads syntax such as an endless `def`. Every other language goes through commonmarker's highlighter, which can write a grammar's scopes as classes; its inline styles would not pass the sanitizer. Each class gets the prefix `hl-`, because scope names such as `source` and `meta` are ordinary words that a theme's rules could match.

### Sanitizing

GitHub keeps some raw HTML and removes the rest, and commonmarker 3.0.1 has no tag filter (#51, checked 2026-12-12), so RDoculous sanitizes the whole rendered page. GitHub's allowlist isn't public. html-pipeline began as GitHub's pipeline, so its list is the nearest public one, and RDoculous depends on the gem for it, adding what commonmarker writes. selma applies the list. sanitize could too, but it needs Nokogiri, which doesn't build its libxml2 on macOS without `xz`.

**RDoculous cleans a page again until nothing changes,** because one cleaning isn't enough. selma judges the HTML by the tags that it then removes, and a browser gets what is left without them. Inside an `<svg>` or a `<math>`, `<![CDATA[` starts text, so selma leaves the tags after it as they are. Outside them, a browser takes `<![CDATA[` for a comment that ends at the next `>`, and reads the tags after it, handlers included (checked 2026-12-27 with selma 0.5.4 and Chromium 160). When a cleaning changes nothing, selma has read the same HTML that the browser gets. The second cleaning takes under 2 ms a page, and changed none of 1,410 Markdown files of gems (checked 2026-12-27).

**The sanitizer comes last, over the whole page,** after commonmarker has rendered it and RDoculous has led its links. Cleaning each piece of raw HTML before that would take less time and code, but a link can become one that runs as it is led: `/javascript:x`, a path from the root, is `javascript:x` from the main page.

A Markdown copy is written from commonmarker's nodes, which the sanitizer doesn't read, so a copy could have a link that its page doesn't.

- **A Markdown file's copy asks the sanitizer about each link,** once the link is led. A list of schemes of the copy's own could come to differ from the page's.
- **Each copy is read back before it's written.** Cleaning raw HTML can take away a tag, such as `<form>`, that kept the text after it from being Markdown. A link that runs a script is then in the file's text and in no node that wrote it. Which links run a script is RDoc's list, as on a comment's page.

A page keeps only the classes that commonmarker and the colors of code need, since a project's class would restyle the page with the theme's rules.

The text of a page can't reach the page around it. commonmarker and selma keep an end tag of an element that the text never started, such as `</div>` or `</main>`, and an element that the text never ends (checked 2026-12-24 with commonmarker 3.0.1 and selma 0.5.4). The first would end the column that holds the text, and the second would take in the rest of the page. So RDoculous removes the first and ends the second. It pairs the tags by the HTML Standard's rules, because a page can leave out an end tag correctly, as after an `<li>`.

Traps:

- No browser is part of the gate. After a change to how RDoculous pairs tags, parse random raw HTML in a browser, and look for text that ends an element around it or leaves one open.
- A browser gives up on an end tag such as `</b>` with eight blocks open inside its element, so an unclosed `<b>` around that many can still reach the rest of the page.
- An id in raw HTML that starts with `user-content-` stays as written, since RDoculous can't tell it from one commonmarker wrote. So does each id and name of an `<a class="legacy-anchor">`, which is the class of the `<a>` with RDoc's ids.
- A browser ends an `<a>` where another starts, so raw HTML that puts a link around a Markdown heading doesn't make the heading a link.
- html-pipeline caps the sanitizer's memory at 5 MB for a page (#62).
- selma 0.5.4 removes a relative URL without a slash, such as `chart.png` (#56), so RDoculous writes `./` before it. A URL that is only a query, such as `?plain=1`, is still lost.
- selma 0.5.4.1 removes an attribute whose value has `://` in it, unless the allowlist has protocols for that attribute of that element (checked 2026-12-30). An image's `alt` has `:all` there, with which selma keeps it whatever it says. RDoculous takes an attribute with a list of protocols for a URL, which it leads and checks, and one with `:all` for a text.
- selma reads a whole `srcset` as one URL, so it checks the scheme of the first alone (checked 2026-12-25 with selma 0.5.4).

### Video players

GitHub shows a paragraph that holds only a link to an attached video, `https://github.com/user-attachments/assets/<id>`, as a video player, and so does a site. Which paragraphs count follows GitHub's Markdown API (checked 2026-12-22): the link must be all that the paragraph's HTML holds, so a paragraph of a tight list, which has no `<p>`, and one with a task's checkbox or a footnote's way back beside the link keep their links.

- **The player's source is that `github.com` URL,** so reading such a page loads the video from GitHub. The source that GitHub's API gives is on `private-user-images.githubusercontent.com` and holds a token, so a published page can't keep it. A request without a login for the `github.com` URL redirects to the file.
- **A build asks GitHub nothing,** so RDoculous can't tell an image's attachment, or a missing one, from a video: the URL says neither. Each of them, alone in its paragraph, is a player that plays nothing.
- **The player has no `<details>` around it,** as GitHub's has, because GitHub titles that box with the file's name, which the URL doesn't hold.
- **A raw `<video>` of an attachment gets `controls` and is muted,** as GitHub's API gives it, so that a reader can start it and hears nothing before turning the sound on (checked 2026-12-22).
- **The sanitizer keeps a video of an attachment only,** so that a project's raw HTML can't put a video from anywhere else on a page, as GitHub's API keeps none (checked 2026-12-22). GitHub also removes what such a video holds, which a site keeps, as it does for any element that the allowlist lacks.

GitHub also makes a player of a link in raw HTML, such as `<p><a href="…">`, and of a URL with a slash, a query, or a fragment after the id. A site keeps those as links.

Traps:

- selma removes the `src` of a `<video>` unless the allowlist lists a protocol for it.

### Math and diagrams

GitHub draws math with MathJax and diagrams with Mermaid in the reader's browser (#58), and so does a site. commonmarker marks both in the HTML, and `rdoculous.js` replaces each mark with a picture, so a page that the browser can't draw still shows the source.

The libraries are files of the site, not a CDN's, so that reading a page needs no other server and no CDN's outage breaks a published site. They take up about 6.5 MB (checked 2026-12-12), so a site has one copy beside the versions. They are the npm packages' files, unchanged, so a diff against a package shows no change of ours, and each has beside it the license of every package it bundles.

A site may contain only files whose licenses ask for no more than keeping their notices (#58), which rules out the defaults of both libraries:

- **Mermaid's ELK layout is left out.** elkjs is under EPL-2.0 or GPL-3.0-or-later. Mermaid's build of an ES module keeps it in one chunk, which RDoculous doesn't copy. Mermaid 12.4.1 uses ELK by default for some kinds of diagram, so `rdoculous.js` sets the default layout to dagre.
- **MathJax draws with its TeX font,** which is under OFL-1.1. Its default font, New Computer Modern, is built from fonts under LPPL-1.3c and GPL-3.0-or-later.

MathJax gets assistive MathML for screen readers, and no speech, because its speech starts a worker that fetches rules from a CDN. Only the menu's `enrich` setting stops that worker; the speech options alone leave it running.

Traps:

- **No test runs a site's scripts,** since no browser is part of the gate. After a change to a script or a move of a library, look at a built page with math and a diagram, in both color schemes.
- Browsers load an ES module only from a web server, so a site opened from files shows its math and leaves its diagrams as source (checked 2026-12-12 in Chrome 143).
- Each library loads other files by their paths beside it, so move its folder whole.
- fastdom gives its license only in its README, and MathJax's TeX font only in its fonts' metadata, so a move of a library has to copy those words into their `LICENSE` files.

## Files that RDoculous can't read

**A file that RDoc can't parse is left out, and the build goes on.** RDoc stops at the first file whose parser raises, and old releases have files that today's parsers can't read, such as a signature that RBS rejects. A release can't change, so its project could never build a site. RDoculous's `Error` has to pass that rescue: a build that left out a file whose `:include:` leads outside the version would publish the rest.

**A page whose lists nest too deep for RDoc is left out too.** RDoc takes AsciiDoc and code for text in its markup, and can find hundreds of lists inside each other there: 1,980 in RuboCop's `cops_style.adoc`, where `rdoc` 8.1.0 stops with a `SystemStackError` as it writes the pages (checked 2026-12-27). By then, other pages list the page, so RDoculous goes through each page's text once when RDoc has parsed it. That fails where writing the page would. On Linux and macOS, both `rdoc` and RDoculous get 1,912 lists deep. On Windows, whose stack is smaller, `rdoc` gets to 574 and RDoculous to 439, since its calls of RDoc start deeper in the stack.

**A Markdown copy can hold less than its page,** because commonmarker allows 1,000 nodes inside each other, which is 500 lists. The page stays, as with `rdoc`, and its copy leads to it.

**In a Markdown file, HTML that a browser could read in more than one way stops the build.** lol-html, which selma wraps, refuses HTML such as a `<script>` after an open `<frameset>`. It has a setting to read it anyway, and selma 0.5.4 never sets it (checked 2026-12-15 in both sources). selma raises a plain `RuntimeError`, so `HtmlPage::Ambiguity` is the one place that matches its message, and a test fails when selma rewords it.

**In a comment, the page has such HTML as RDoc writes it.** RDoculous reads the raw HTML of a comment in Markdown only for what it adds, the link check and the copies of files, so it goes on without them for that HTML, and says so. The page's Markdown file leaves the HTML out, since RDoculous can't tell which of it the page hides.

Traps:

- Any code that hands raw HTML to selma, or to html-pipeline, goes through `HtmlPage::Ambiguity.guard`, unless the same text has already passed it. A call outside it stops the build with a backtrace for a fault in the project's HTML.
- RDoc wraps every fault raised in a page in an `RDoc::Error`. `Theme::Invocation` runs RDoc, so it is the place that finds an `Error` of RDoculous's in the cause. Any other fault keeps its backtrace, which is what a maintainer needs for a fault no one expected.

## Themes

The default theme is RDoc's Aliki theme with some of its partials replaced through RDoc's hooks, so each move of the RDoc pin brings Aliki's fixes. RDoculous copies a partial of Aliki's only where no hook would do: the list of classes, which Aliki always opens. A test renders the copy beside the original, and fails when Aliki's markup moves.

[Folio](folio.md) and [kumiko](kumiko.md) change the structure of every page, which no hook of Aliki's allows. Each is a `Theme::Templated`, which renders templates of its own and gives up Aliki's fixes in exchange. It keeps the rest of `Theme`: RDoc's generation, Aliki's search, the pages RDoculous adds, and the ids of each class page. What no one theme decides is shared: `ClassPage` has how a class page divides into sections and groups and how a signature is written, and `Templated`'s namespace and `theme.js` have which versions a page links, the search, and the scheme toggle. Templates hold only markup, so those decisions are tested without a build, and a fix reaches every such theme.

- **`Theme::Factory` stands in for a generator's class,** because RDoc makes a run's generator with only its store and options, and a theme also needs the switcher and the sidebar of the version it renders. The settings are the one place that chooses the theme.
- **A templated theme's files are in the site once,** in `theme/` beside the versions, since every version is built by the same RDoculous. The fonts are among them, so that a reader's browser loads nothing from another server.
- **A site has nothing under the AGPL,** so that nobody's docs come under it. RDoculous's templates, style sheets, and scripts are under MIT, and `REUSE.toml` finds them by their file types. Markup that a Ruby file writes isn't found that way, so put markup in a template.
- **The license notices of Aliki and of RDoculous are in every version's folder,** because RDoc copies Aliki's files there without the notice that the MIT license requires, RDoculous's are under that license too, and a copy of a version's folder has to keep both.
- **The switcher is a `<details>` outside Aliki's header.** It works without JavaScript, and a switcher inside the header would need a copy of Aliki's. A site with one version has none, and the header shows the version instead, so a page shows it once.
- **On a phone, the browser decides whether the header has one row or two,** because only it knows how wide the project's name is in the reader's font. RDoculous puts Aliki's header, the switcher, and the sidebar's button in one element, which is a wrapping flex container on a phone and has no box on a wider window. So the header is right when it first shows, and without JavaScript. A script that measures the name and picks a layout would leave readers without JavaScript the wrong one.
- **A script measures the header's height,** because CSS can't give one element's height to another, and the places of the sidebar and of a heading that a link leads to depend on it. It is in the page, not in `rdoculous.js`, which runs after the browser may have scrolled to the heading in the page's URL. Without JavaScript the sidebar can't open, and headings leave room for a header of two rows.

Traps:

- **A class page's ids are the link check's.** When a template gains or loses an id, the test that compares a built page's ids with those RDoculous notes fails. An id that only the theme gives goes in that test's list; one of Aliki's has to stay.
- Partials share one binding per page, so a local set in one is visible in the next. Give each local a prefix that no other partial uses, such as the theme's name.
- Templates render in the generator's binding, where `RDoc` means `RDoc::RDoc`. Write `::RDoc::NormalClass`.
- In the default theme, `@options.title` is the header's title while a partial renders, which leaves out the version on a site with a switcher. `@title` always has it.
- RDoc joins a partial's name to Aliki's folder with `Pathname#+`, so a partial of RDoculous's needs its full path.
- `rdoculous.css` repeats Aliki's header height for its phone layout. A test fails when Aliki's moves.
- On a phone, `header.top-navbar` has no box on a site with a switcher. Give a background, a border, or a `z-index` to `.rdoculous-bar`.
- RDoc names the variable that collects a partial's output after the partial's file, so a partial that renders another of the same name loses its own output.
- Naming `RDoc::Generator::Aliki` before `rdoc/rdoc` loads makes Ruby warn of a circular require, which fails the tests.

### The contrast of a templated theme's text

A templated theme's text meets WCAG 2.2 AAA in both color schemes, or AA with a reason listed in `test/integration/text_colors_of_themes_test.rb`. That test reads only the style sheet, which doesn't show which element is around which, so it measures every text color on every ground that a browser could paint it on. It can fail on a pair that never appears, and doesn't miss one that does.

- Declare a text color with a ground meant for that color alone, or the test measures every other color on it.
- Use only the colors that `:root` declares. The contrast of a `color-mix()` with `transparent` depends on the ground behind it, so the test refuses it.
- A ground that holds a page's content, such as a caution's, needs colors for everything inside it. Kumiko's redefines the palette, and the test measures that rule because it is in the test's list. Folio's switches to the opposite color scheme.
- The colors of code and a project's style sheet are outside the test.

## The sidebar

The sidebar divides a version's pages among sections, each a folder of pages, and the first section whose pattern covers a file holds it. A run's sidebar is built once, because taking a page's title walks its document.

- **A section without a pattern is another kind of section,** which takes the pages that no other section holds, so no code asks whether a section has a pattern. It must not select every Markdown file it holds, as a section with a pattern does, or a build would publish a version's test fixtures.
- **A group is a section inside a section.** Its pattern and calls are paths from its section's folder, so that a maintainer doesn't write that folder again in each. RDoculous joins the folder on as it reads the settings, so everything after that matches paths from the root.
- **A section's `Naming` decides what its mode changes,** so another mode is another class, not a branch in `Folder`.
- **No folder's title is a link.** A group's pages can come from several folders, so a group has no index to link to, and clicking a title would then do two different things. The folders' indexes stay for links from other pages and sites.
- **A regular expression reads a heading's text, not its HTML,** which a pattern written against what the reader sees would miss or break.
- **dry-inflector humanizes names.** It has no dependencies, where ActiveSupport would add 11 gems to the app, two of which compile C extensions (checked 2026-12-12 with dry-inflector 1.3.1).

## Pages of source files

A file gets a page of its source when its type is in the `with-files` of the section that holds it. The same `Sections` choose which files a build reads and which get such a page, so the two can't disagree. Examples are files like any others, since projects keep them under many names, and their pages come from the same run as the rest: RDoc builds a page's sidebar, search, and links to classes from the run's store, so a separate run would give them none of the version's.

RDoc drops files of some of the types that `with-files` can have, such as `.yml`, also when it's given them by name, and it says nothing of a file that isn't text. So `VersionRun` adds these files after RDoc has made its choice, and has the build print the ones that don't get a page.

`Listing` is the parser that makes these pages. RDoc makes pages of the classes in a Ruby file, and none of the file. When the reference has the file's code, `Listing` runs RDoc's parser too, since RDoc keeps one file for each path and both have to come from it. RDoc's documented way to add a parser doesn't fit, because it matches a file's absolute path and registers the pattern for every run.

RDoc keeps a comment only with the code below it, so RDoculous finds a Ruby file's leading comment itself. Prism lists the comments, as Ruby reads them, because a scan by patterns would take a line of a heredoc that starts with `#` for one. Only a Ruby file's page shows such a comment, since Prism also reads much JavaScript and shell as Ruby.

## Pages RDoc doesn't write

Sites published before RDoculous have pages at two paths that RDoc doesn't write, and other sites link to them: the main page at its file's path, such as `README_md.html`, and an `index.html` in each folder of pages. The theme renders both as it renders every page.

RDoc writes the page of a class `Docs::Index` at `Docs/Index.html`, and on a disk that ignores case, the index of `docs/` would replace it. So that index is at `docs/index.folder.html`, a name that RDoc can't give a page, and a link to the folder leads there. That's so on every disk, because a site has to have the same addresses wherever it's built, and can move to another disk.

A main page in a folder, such as `profile/README.md`, therefore renders at two paths, from which one relative URL can't lead to the same file. So RDoculous parses a Markdown file anew for each page it renders, and leads its links from that page's path, since a parsed document whose links are led can't be led again. A `<base href>` would break the theme's links.

Traps:

- RDoc writes a dot in a folder's name as an underscore in its pages' paths, so take a page's path from RDoc and never build it from the file's.
- RDoc gives the main page's file the path `index.html`. The sidebar lists the file at its own page, so compare `http_url`, not `path`, to find the page being read.
- RDoc takes the description of any page but a Markdown file's from its first run of words that ends with a period and has neither a slash nor a colon, so an index's text is a sentence without a path.

## Markdown files of pages

Each page has a Markdown file beside it, so that an agent, or a person who gives the page to one, reads it without the HTML of its header, its sidebar, and its scripts.

- **A file is made from what its page is made from, never from the page's HTML:** RDoc's parsed comments, a guide's Markdown, and what `ClassPage` has of a class. So a class has the same file in every theme, and a change to a template can't break it.
- **commonmarker writes each file from a tree of nodes,** which escapes text such as `*args` and keeps code as it is. RDoc's `ToMarkdown` loses links to classes and methods, doesn't escape such text, drops a code block's language and a table's cells, and wraps lines at 78 columns (checked 2026-12-22 with RDoc 8.1.0).
- **Each line of RDoc's markup becomes HTML before it becomes nodes,** because RDoc works out which words are links to classes and methods in its HTML formatter alone.
- **The version and a class's signatures come first,** since an agent may read only the start of a file.
- **The first line says when a page isn't the latest release's,** since an agent can land on any version from a search, and nothing else in the file tells it that another version exists. It calls the other version the latest, not a later one, because a prerelease can be higher than the latest version.
- **The latest version's docs are built before any other's,** because a page's first line depends on whether the latest version has that page. Only the pages' URLs outlast that build: its store holds everything it parsed. Adding the lines after every version is built would write each file twice, and would have to tell RDoculous's files from the project's.
- **A page is the same page in another version when it has the same path.** RDoculous doesn't follow a renamed file or class, so such a page counts as one that the latest version lacks.
- **The page's sanitizer finds what a guide's raw HTML hides,** such as a comment or a script, so the file and the page can't disagree about it.
- **Each part of a file starts at the first level of heading,** and what holds the part moves its headings down, so no part has to be told how deep it is.

A file of the project's that RDoculous copies can have the path of a page's Markdown file. The copied file stays, because the links in the project's docs lead to it, and the links to the page's Markdown file lead to it too. To tell such a page apart, RDoculous would have to write it a second time, without the link in its head, for a pair of files that none of 684 gems had (#303).

One partial writes the links in the head of every theme's pages: to the page's Markdown file, and to the `llms.txt` that covers the page. RDoc puts a page's template right after `_head.rhtml` and leaves the head open, so what RDoculous puts before the template is in the head too.

Traps:

- What a class's page shows is in each theme's templates and in `MarkdownFiles`, and no test compares the two. Change both.
- The link check reads the notes of pages, not Markdown files. A test follows the links of a built version's Markdown files instead.

### Links to source

A Markdown file links each method to its lines, and each page made from a file to that file, at the repository's host. A link has the release's tag, or for trunk, the commit's id, since a later commit can move the lines on a branch. The files of a project that git can't read may be in no commit, so they have no such links.

- **git says which remote the project has.** `git ls-remote --get-url` prints the address of the remote that the current branch follows, or else `origin`'s, with the person's `insteadOf` settings applied, and sends nothing over the network. In a fork whose trunk follows the original repository, `origin` alone would be the fork, which may not have the commit.
- **RDoculous doesn't take the address from a gemspec.** Its `source_code_uri` and `homepage` are set in Ruby, which RDoculous never runs, and a homepage can be any website.
- **A remote's address can hold a password,** as in `https://user:token@github.com/…`, so RDoculous takes only the host and the repository's path from it.
- **RDoculous knows the hosts in `Hosting::HOSTS` alone,** because each has its files at a different path. For any other, a guess would publish links that lead nowhere. All three take `#L3-L12` for a range of lines (checked 2026-12-22 in the scripts of GitHub, GitLab, and Forgejo, which Codeberg runs).
- **An alias leads to its original's lines,** since RDoc doesn't keep the line of the `alias`, and the original has the code that runs.
- **An attribute has no link,** because its declaration has nothing that its entry lacks.

Traps:

- A commit that nobody pushed has links that lead nowhere until someone pushes it. RDoculous can't tell without asking the host, and a build asks it nothing.
- RDoc counts a C function's lines after it removes the `#ifdef HAVE_PROTOTYPES` blocks before it, and gives the lines of a function that a comment such as `/* in cart.c */` places in another file as lines of the file that has the comment. Links to such functions lead to the wrong lines.

### The actions on a page's Markdown file

Each page lets its reader copy its Markdown file, or view it. One template writes the two actions for every theme and for the front page, and each theme's style sheet draws and places them.

- **A page has the actions in every place where they can be,** and its style sheet shows those that the window has room for. A script would move them after the page first shows. A keyboard and a screen reader skip the hidden ones, and reach the others in the order in which they show.
- **What writes a page's title writes the actions under it.** On most pages the title is in the page's text, where no template reaches. RDoc's formatter lets `UnderTitle` write after a heading, and RDoculous finds the end of the title in the HTML of a Markdown page, which it writes itself. Rendering the title apart from the rest would change the ids of later headings and lose a footnote in the title, because commonmarker numbers the first and looks up the second within one document (checked 2026-12-24 with commonmarker 3.0.1).
- **The actions go into a page's text after RDoculous notes its links,** so that the link check doesn't read the link to the Markdown file, and the build doesn't take that file for one of the project's to copy.
- **Aliki's templates have no place for the actions, so the default theme makes two.** The column's actions are in a box around Aliki's partial for "On This Page". On a class's page, no partial comes between the title and the description, so the theme gives Aliki's template a class whose description starts with the actions.

A copy of a page is for pasting away from the site, where a link needs its whole address. A build can't write that address, since it doesn't know where the site will be. So the files keep their relative links, and `rdoculous.js` completes them in the text it copies, from the address that the browser has.

- **The script finds the links with one pattern, not a Markdown parser.** commonmarker writes the files, and it escapes the characters of text that Markdown gives a meaning, so the pattern has to know only an escaped character, code, a link's URL, and a tag. A parser in JavaScript would be one more library in every site. A test holds the pattern to the links that commonmarker reads in what it writes, so a move of commonmarker that breaks it fails the tests.
- **The script starts to write to the clipboard before it has the file,** because Safari allows a write only while it handles the press ([WebKit's account of its Clipboard API](https://webkit.org/blog/10855/async-clipboard-api/)).

Traps:

- **No test runs the script or lays out a page.** After a change to either, look at each theme at 320 pixels, at both sides of each width where its layout changes, and with scripts off.
- A title that leaves an element such as a `<b>` open puts one around the actions, so select them as descendants of their box, not as its children.
- Chromium matches the media feature `scripting: enabled` with JavaScript turned off (checked 2026-12-24 with Chromium 160 through its DevTools protocol), so a `<noscript>` hides the button that only a script can run.
- The sanitizer keeps a Markdown page's HTML from looking like the actions. Raw HTML in a comment stays as written, so it can.
- In a block of raw HTML, the script can take text that looks like a Markdown link, as in a `<pre>`, for one.
- The pattern is in the syntax that JavaScript and Ruby share, because the test reads it from the script.

### The lists of pages for agents

Each version's folder has an `llms.txt`, in the format of [the llms.txt proposal](https://llmstxt.org/) (v2.1). The proposal has an agent use the most specific file that covers a page, so each file covers one version. That also serves a project whose site is at `https://<owner>.github.io/<project>/`, since it can't publish a file at the host's root.

- **Only the file at the site's root lists versions,** because a file covers what is under its path, and the other versions aren't under a version's folder.
- **Each section is one flat list.** In the proposal's format, a section holds a list in which every item starts with a link, so there is no place for the title of a group or a folder inside a section. Its pages are in the list, in the sidebar's order.
- **A link has the page's name and no description,** so that the file stays short enough for an agent to read whole.
- **The summary comes from the gemspec,** because its author wrote it as a summary, where a README's first paragraph can be a badge or a notice. A gemspec is Ruby, and RDoculous runs nothing that a version's files hold, so it finds a string written out in Prism's syntax tree. When a project has several gemspecs at its root, nothing says which one is the project's, so the file has no summary.
- **A file of the project's at the path stays,** as with a page's Markdown file. The build doesn't report it, since agents still find an `llms.txt` there.

Trap: the sidebar's order is in each theme's templates and in `FolderNames` and `ClassNames`. A test compares them.

## Versions and their folders

A release is a tag with a version that RubyGems reads, ordered as RubyGems orders versions, because a Ruby project's version is its gem's. Releases are chosen from the tags, and then by whether each has docs. The `versions` and `root` settings are each read as an object of a class for each value, `Lineup` and `Root`, so no other code asks which value a project has.

- **Only `ReleaseTags` knows the form of a tag,** which the `tags` setting gives, so no other code matches a tag or takes a version from its name. In a repository that holds several gems, each gem's release tags have its name, and that name can change. A `Release::Tag` has two names: the tag's whole name, for git and for addresses on the host, and `v` with the version's number, for people.
- **The text before a version is plain text.** git's `tag --list` takes a glob, and a tag's name can have `{` or `]`, so RDoculous lists every tag and matches them itself.
- **A release whose commit doesn't have the project's folder has no docs,** since a gem can be older than its folder. `GitCheckout` asks git about every tag in one run, and only the tags that have the folder take part in the choices that follow, so the latest release always has docs. The build prints the releases that the settings would have chosen, not every such tag.
- **A version with nothing to document takes no part either,** trunk included, because RDoc writes `index.html` only when it parses a file, and the front page and the switcher lead there. Parsing is much of a build, and RDoc parses every Markdown and RDoc file, so a version whose main page is one of those has docs, and RDoculous knows it by the page's name. Without such a page, RDoc can pass over every file: it parses nothing where it chooses nothing, a file that isn't text, or code that the settings keep out of the reference (checked 2026-12-27 with RDoc 8.1.0). Then RDoculous has RDoc parse the version (`Trial`), instead of repeating those rules. Only a version that would take a folder is asked. When a release has nothing, the places are chosen again without it.
- **Releases that share a version share a folder,** a `Series`, which has the docs of the highest of them, a prerelease or not. A series that has only prereleases then has docs, and its release takes over the folder. A folder for each tag would keep every prerelease in the switcher after its release replaced it. Two tags of one version, in two forms or written two ways, are in one series too, and its release is the tag whose name sorts last, so every build chooses the same one.
- **The oldest version cuts the tags before anything else chooses among them.** Cutting afterward could leave a latest release that the site leaves out.
- **The latest version is the highest release that isn't a prerelease,** as `gem install` chooses, or trunk before there is one. When trunk has nothing to document either, it's the highest prerelease, so that `latest/` leads to docs whenever a version has some. Everything that needs the version asks `Versions#latest`. Only `ReleasePlaces` applies the rule by itself, because with `versions "latest"` a prerelease has a folder for no other reason.
- **When no version has docs, `Versions#latest` is trunk,** which then isn't among the versions, so that pages and themes never have to do without a latest version. Whatever builds or links to the latest version's docs asks `Switcher#listed_latest`, which is empty then.

### The latest folder

`latest/` is a path that always leads to the latest version's docs, so a project links to it once. It is a second place for a version, not a version of its own, so the switcher, the front page, and the link check count each version once.

When the pages don't give canonical addresses, it is a copy of the version's folder. A redirect at `latest/index.html` would leave deep links such as `latest/Cart.html` with no page. The copy works because both folders are one level below the root and links within a site are relative. When either folder is the site's root, a copied page would lead one folder off, so RDoculous runs RDoc again for the second place, at the cost of that version's build time. With canonical addresses, each page gives its address in the folder it is in, so a copy would give the other folder's addresses, and RDoculous runs RDoc again there too.

When a prerelease has the folder of the latest release's series, the latest release has no folder but `latest/`, which is then its own folder and counts as a version's.

### Canonical addresses

With a canonical address, maintainers choose a site, never a version. Each version's docs are separate documents, so a page's address leads to the same folder on the chosen site, and a page in `latest/` gives its address in `latest/`. RDoc's `canonical_root` option in a version chooses a site in the same way. `rdoc` writes a page's path right after that root, but on a site that address would lead to no page, and the pages of every version would claim it. Every page gives the address of its file, `index.html` included, so one rule covers them all.

RDoculous sets RDoc's `canonical_root` option to the address of each run's folder, so RDoc writes the link from Aliki's and the templated themes' page heads, and RDoculous doesn't change RDoc's HTML.

Traps:

- An index without a main page has no `current` object, so RDoc gives it the bare `canonical_root` of the generator's options. RDoc makes every other page's address from the store's options. RDoculous therefore gives the generator a copy of the options, whose `canonical_root` is the address of `index.html`.
- RDoc puts the path of a file's page after the root as it is (RDoc 8.1.0, checked 2026-12-27), so RDoculous gives it that address with [the escapes of a URL](#links). The root is an address already, so it stays as it is.
- RDoc takes a page's address from its file's path, so it would give a second page of one file, as the main page's copy is, the first page's address.

### Docs at the root

With docs at the site's root, a file of theirs could sit where the site puts `latest/`, `libraries/`, or a version's folder. RDoc and `FileUtils.cp_r` would both mix the two without a word. So the parts at the root are put there first, and the build stops at a folder that is already taken. The latest version's docs are built before them, and wait in a folder of their own until the build has looked.

Some pairs of `root` and `versions` ask for docs that the site doesn't build, and RDoculous stops at those by the settings alone. Judging the tags too would make a build start or stop failing when a project tags a release.

Traps:

- RubyGems drops trailing zeros from a version's canonical segments, so `1.0.0` has no minor segment.
- RubyGems reads an empty string as the version 0, so a tag named `v` or an `oldest-version ""` would pass for a version.
- `Gem::Version#segments` isn't in RBS's signatures of RubyGems, so Steep rejects it. `canonical_segments` is there.

## The front page

The front page is HTML that RDoculous writes outside RDoc's templates, since Aliki's layout assumes a header and a sidebar. A test keeps its style sheets the same as those of the latest version's pages.

A site has a front page whenever no docs go to its root, whatever the `root` setting is, because the site's address always has to open a page. When no version has docs, `NoDocs` writes the page in place of the project's template, which can count on a version, as the documented example does. That page doesn't link a style sheet or a script, since RDoc and RDoculous put those into a version's folder. Its colors are the browser's, in the scheme of the reader's system.

The front page has the color scheme that the reader chose with the theme's button, or else their system's. Each theme has a script for it, which `scheme_scripts` lists, so that a project's template gets it too. The scripts of the versions' pages don't fit: Aliki's stores the system's scheme as though the reader had chosen it, and stops where a page can store nothing, and `theme.js` works the button and the meta element of a version's page. Each script runs before the style sheets, so that nothing paints in the other scheme, and again on `pageshow`, because a browser keeps a page for the Back button.

- **Folio's and kumiko's style sheets follow the system by themselves,** so their script does something only for a choice.
- **Aliki has its dark colors under `data-theme="dark"`,** where a project's style sheet [puts its own](../how-to/match-your-website.md#use-your-color), so the default theme's script sets that attribute. Without scripts nothing does, so `rdoculous.css` repeats the Aliki colors that the front page uses, and a project's dark colors don't apply there. The default theme's versions' pages stay light then.

Trap: Aliki's script stores the scheme that a version's page first shows (RDoc 8.1.0, checked 2026-12-27), so after that the default theme's front page can't tell it from a choice, and keeps it when the system's scheme changes.

A browser keeps a choice for a whole host, not for one site, and Aliki keeps it under another name than the templated themes. Aliki also stores a scheme that nobody chose, so its name can't be read as a choice. So `rdoculous.js` notes a press of Aliki's button under the other themes' name, and that note counts on every page of every theme. In [a set of gems](#a-set-of-gems), the choice then counts on the list and on every site. It counts on another project's RDoculous site at the same host, too: telling a set's pages from others would take a flag in the templates of every theme (#250).

A version's page applies the choice again on `pageshow` too. In the default theme, `rdoculous.js` then presses Aliki's button, only when the reader has chosen a scheme and the page shows the other one, because nothing else has Aliki's script change the scheme together with the button's icon and name. A copy of those in `rdoculous.js` could come to differ from Aliki's. Aliki's script then also writes its message for screen readers, as after any press.

Traps:

- **No test runs these scripts.** After a change to one, press the button on a page of each theme, and look at a page of the other and at a front page of each. Then go back to a page from before the press.
- **In Chromium, folio and kumiko follow the choice even without `pageshow`,** because Chromium sends a page that it kept the `storage` events that the page missed. Firefox and WebKit don't (checked 2026-12-30 with Chromium 160, Firefox 162, and WebKit on macOS 27.2.1). So go back in one of those two.

A project can replace the front page with an ERB template, because a style sheet can't add markup such as a website's navigation. That template, and the one for [the list of a set](#a-set-of-gems), are the only files of a project whose Ruby RDoculous runs, in the same process. RDoculous reads it from the commit that `HEAD` points to, never from a release, and loads nothing else of the project. RDoculous's template has the same locals, so it is an example.

## The output folder

RDoculous takes or refuses an output folder by calling RDoc's check, so a person who knows what `rdoc --output` does to a folder knows what RDoculous does, and a move of the pin changes both.

**A build never deletes anything from the output folder.** Replacing the folder whole would delete a file that someone added, such as a `CNAME`, unless RDoculous kept a record of what it wrote, and RDoc keeps none. The cost is that a page the new site lacks, such as a release's after a change of `versions`, stays until someone deletes it.

The site is built in a hidden folder beside the output folder and moved in once every link is checked, so a failed build leaves the old site alone. RDoculous renames each file into place, because a rename replaces a file whole, and nobody then reads a page half written. RDoculous holds back signals during the move. SIGKILL can still leave a mix of two sites, and the hidden folder.

- **On Windows, a build writes into a page that a program has open,** as `rdoc` does. Windows refuses the rename then, and allows the writing when the program shares the file for it. Where the program doesn't, a build stops at once, and so does `rdoc` (#289). Someone who reads the page meanwhile can find it half written. Beside a program that opened one file after another for 2 ms each and shared them for writing, 0 of 40 builds stopped, and 7 of 40 runs of `rdoc`. When it shared them only for reading, 54 of 80 builds stopped, and 36 of 40 runs of `rdoc`. Without such a program, Windows refused none of the 17,760 renames of 40 builds (checked 2026-12-27 on x64, with Ruby 4.1.0 and RDoc 8.1.0).
- **A build never writes into a file that has a second name.** RDoc hard-links its style sheets and scripts into a site, so a file there can be the one in an installed gem. A rename leaves the gem's alone. When Windows refuses the rename of such a file, a build stops, unless the new site's file is that same one. `rdoc` writes into it, and changes the style sheet of the other RDoc that it was linked to (checked 2026-12-27 on Windows, with RDoc 8.1.0).
- **Each file moves by itself, never a folder with what is in it.** Windows refuses to rename a folder while any file in it is open, even in a program that lets others move the file. With one file at a time, the build also knows which one is in the way. In return, moving a site of 5,000 files into a new folder takes about 0.1 s on Linux and 3 to 4 s on Windows, where whole folders took 12 ms (checked 2026-12-27). Over an earlier site, whose folders are there already, each file moves by itself in any case.

RDoculous passes `--force-output` to every run, which turns off RDoc's check for the folder it built itself. RDoc's check guards the output folder instead.

Traps:

- `Dir.mktmpdir` makes a folder that only its owner can read, so move what the hidden folder holds, never the folder itself.
- `FileUtils.mv` puts a folder inside an existing folder of the same name, so the move goes file by file.
- `FileUtils.cp` and `FileUtils.install` put a file inside a folder that has the file's path, and say nothing. `FileUtils.copy_file` raises an error there.
- `FileUtils.cp_r` over a site that `rdoc` wrote empties the style sheets and scripts of the site and of the installed gem, since it opens one file to read it and to write it (checked 2026-12-27 on Windows, Linux, and macOS, with RDoc 8.1.0 and Ruby 4.1.0).
- On Windows, Ruby raises `Errno::EXDEV`, "Improper link", when a folder can't be renamed because a file in it is open, though both paths are on one disk. For the file itself, it raises `Errno::EACCES` (checked 2026-12-27 with Ruby 4.1.0-preview2).
- On Windows, `Dir.mktmpdir` deletes what it can of its folder, and says nothing of a file or folder that another program keeps (checked 2026-12-27 with Ruby 4.1.0-preview2). So a hidden folder can stay beside the output folder.

### Names that a disk takes for one

A disk that ignores case can't have both `Docs/`, the folder of a module's classes, and `docs/`, a folder of pages. RDoc writes one folder, and a server that tells case apart then finds nothing at the other name. In the output folder, a file or folder of an earlier build can also keep its name after the project changed the name's case (#286). In both cases, RDoculous does what `rdoc` does, and says nothing. The cases are rare, and a build on Linux into a new folder, as in CI, has the right names.

## Settings

Settings come from the checkout before any version builds, so a wrong file stops the build first, and every version has the same settings.

`rdoculous.schema.kdl` is the one description of the settings file, and RDoculous checks the file against it at run time, so the schema that a release publishes is the one it enforces. No Ruby library reads KDL Schema (checked 2026-12-12 against ferro-kdl, kdl-rb, and the implementations that kdl-org/kdl's README lists), so `Schema` reads the rules these settings need, and a test fails when the schema file uses another. The schema can describe only a file's shape. Whether a style sheet is in the commit, an expression compiles, or a version is one that RubyGems reads is checked apart from it.

- **The project's root is a folder with a settings file,** not one with a gemspec, nor one that an option of the command gives. Some repositories have gemspecs in folders and one site for them all, and a gem with a site to itself needs settings anyway, for the form of its tags. In a folder without settings, such as `docs/`, the command builds the project around it.
- **A file given with `--config` replaces the project's settings, and not its root.** Merging the two files' settings would let a setting that the person didn't give count, from a file that they set aside. The given file must exist, since a build without it would ignore what the person asked for, and its paths lead from the project's root, so that a setting means the same in either file.
- **A path pattern covers a file by the path of any folder it is in,** as `.gitignore` does. Matching the file's path alone would let through files two folders down, because a trailing `**` in `File.fnmatch?` matches one level only (checked 2026-12-12 on Ruby 4.1.0-preview2).

Traps:

- A misspelled `main-page` stops nothing. Each version looks for the file among its files, and falls back to its RDoc options' `main_page`, and then to its README.
- ferro-kdl gives byte offsets, so counting characters misplaces the line of a fault after a multibyte character.

## A set of gems

With `gems` in its settings, a project is a set: several gems, each with a site, and a list of them (#250). `Build::Plan` finds out once whether a build is of a project, of one gem of a set, or of a whole set, and nothing after it asks.

A gem of a set is an ordinary `Project`, with settings from more than one file. The site of a gem is an ordinary `Site`, which knows only that its shared files can be beside it. So whatever RDoculous learns to do for a project, it does for a gem.

### Settings from two files

`SettingsLayers` has the settings that count for a project, from each place that has some: the gem's file, the block of `gems`, and what the set's file has for every gem. A setting that a file can have once comes from the first layer that has it. Those that a file can repeat come from all of them, which is why a line in a gem's file can't bring back a file that the set excludes.

- **Each layer has the files that its paths lead to,** since a style sheet in the block is in the gem's folder, and one outside the block is at the set's root.
- **The gem's sections and calls come first,** because the first section that covers a page holds it, and the first call that matches it names it. After the set's, a gem's would often have no effect.
- **KDL Schema can't say which settings go with which,** so `SettingPlaces` does. The schema has the block's settings as references to those outside it, so that each has one definition.
- **The build looks at every file before it starts,** in the process that a person started, so that a mistake in the last gem's settings doesn't cost them the build of the others. A person hears of every mistake at once: `Judgment` finds those of one file by itself, and `SumOfLayers` those that two files have only together, wherever both have a shape that can be read.
- **Only a file that says which folders are gems becomes a `GemSet`.** `GemSet::Candidate` decides that, for a build at the root and for one in a folder below it, so nothing that has a set has to ask. When what `gems` takes is wrong, it stops the build with the mistakes of that file alone. Nobody can then tell whether a folder is a gem, and building it as a project by itself could publish what the set excludes.

RDoculous looks for a set above a gem only inside the gem's repository. A settings file can name a template, whose Ruby a build runs, and in a folder such as `/tmp`, anybody could have put one above the gem. A folder in another repository, such as a submodule, isn't a gem of the set for the same reason: built alone, it would lack the set's `exclude`.

### Processes

One process can't build two sites at once, since RDoc changes the current folder, and Windows can't fork one. So a build starts a process for each gem, with the hidden command `build-gem`, and `Crew` keeps as many going as `--jobs` says.

- **A process builds one gem, and ends.** Its memory goes with it, so a build takes memory for the gems that it builds at once. Processes that each build one gem after another would save about half a second a gem, and grow.
- **The process starts through `exe/rdoculous`,** because Fledge sets up the app's gems only for a process that starts with one of the app's programs.
- **The two talk through files in a folder,** a `WorkFolder`: a job, a log, and a result, in JSON. A pipe for each would have to be read while the build waits, or a process with much to say would stop. The log has standard output and error in the order in which RDoc and RDoculous wrote them, and a build relays it whole, so messages of two gems never mix.
- **A process without a result failed,** and what it printed is the reason, such as the backtrace of a fault that nobody expected.
- **A process ends when the build closes a pipe to it,** its `Lifeline`, and not by a signal. In the app on Windows, the process that the build started is Ruby's, which starts the app as another one, and ending the first would leave the second running. The system closes the pipe too when the build is killed.
- **The process doesn't read the pipe as its standard input.** It moves it to another descriptor. On Windows, Ruby changes standard input for a moment when it starts a program, such as git, and that waits until a read there is over, so the process would hang (checked 2026-12-29 with Ruby 4.1.0). Only a test that builds whole sites on Windows finds this.
- **Temporary files of the process are in its `WorkFolder`,** which the build deletes, because a process that ends in this way deletes nothing.

### What the sites share

A site alone has `libraries/`, and `theme/` for a templated theme. In a build of a set, both are once in a folder beside the sites, and `SharedFiles` is the place that knows which.

- **The folder has RDoculous's version in its name.** With `--keep-going`, and when someone replaces the site of one gem on a server, sites that different releases built are beside each other. A page needs the files that its release was made with, since a library's files move from one release of it to the next.
- **A gem built alone holds these files itself,** and nothing outside its folder changes. So it can replace a site from a whole build, by any release of RDoculous.
- **Each version's folder still has its own scripts and style sheets from RDoc,** as in every site, because RDoc writes them there. They take up about 0.15 MB a version.

### Publishing

A build of a set publishes everything or nothing, as a build of one site does. On GitHub Pages, a publish replaces the whole site, so a gem that failed would disappear from there without a word.

With `--keep-going`, a gem that failed keeps the site that it had. The build deletes what the process wrote of the new one before anything moves, or its pages would replace some of the old ones. The list then needs the version that the old site has, and not the one that failed, so each gem's site says it, in `rdoculous.json`. The list of an earlier build couldn't, since someone can replace one gem's site after it.

## The link check

Each run of RDoc notes the links and anchors of its pages while it writes them, and the check reads those notes. Reading the finished pages again costs more than it finds. For setdef/RatatuiRuby's 4,274 pages, a build took about a minute, reading the pages again 23 to 25 seconds more, and checking their 1,399,803 links 16 to 17 seconds; most of those links were the theme's, and all 267 broken ones were in pages' markup (checked 2026-12-12 at RDoculous 609e3fb, Linux).

So the check covers the links and images that a project writes, and not the theme's. A test reads every page of a built site for those, so a broken link in a template fails RDoculous's tests and never a project's build. RDoc's class template has no hook, so RDoculous lists the ids it writes, and a test compares that list with a built page.

RDoc's parser of plain text takes each file that no other parser does, such as a `Gemfile`, and makes a link of a word with brackets after it. Code is full of brackets, and nobody writes RDoc's markup there. So the check skips the links of such a file, a `PlainFile` (#259), and its headings still count as anchors.

RDoc also makes a link of code in a comment, such as `row[i]`, which leads to a page named `i`. It stays on the page (#246), so the check has to tell it from a link that someone meant (#259). If a build stopped at such text in a release, nobody could mend it.

- **The rule goes by the text alone,** never by the files that a version has. The same text would otherwise stop the build of one version and not of another. `BracketedWord` has the rule.
- **A slash, a `#`, or a dot isn't enough to tell,** since code has them too, as in `heap[i/2]`, `param[#write]`, and `row[user.id]`. So a path counts only with an extension that files have. In the comments and `.rdoc` files of 677 gems and Ruby's library, `word[target]` had 1,249 texts. Where someone meant a link, the target was a URL or in one of RDoc's schemes, and never a path, a file's name, or an id (checked 2026-12-27 with a pattern, not with RDoc). So the rule costs little where it takes a link for code.
- **RDoc's nodes don't say whether a link's text had braces,** and `{row}[i]` is a link that someone meant. `BracketedWords` marks the others where RDoc's parser reads them.
- **RDoc leads `www.example.com` in a text to a page of that name on the site.** Nobody meant that link, so the check treats the address as it does `row[i]`.
- **A name with a heading, such as `README@Set+up`, is a link that someone meant only when what follows the `@` reads as one.** RDoc links such a name whatever follows, and the form is also that of a branch, a version, a commit, and a date, so `HeadingReference` takes what follows for a heading only when it has a capital or a `+`, and isn't `HEAD`, a version, a commit, or a date. A lowercase label, with hyphens or without, is passed over, since it can be a branch. In the comments of installed gems, what people meant as a link has a `+` or a capital.
- **A name in code is never one,** though RDoc links it in `<tt>` and in backticks too. Writing code is how someone says that a text isn't a link, and a stop in a release couldn't be mended.
- **A build says nothing of a text that it takes for code** (#295). Nobody meant it as a link, so there is nothing to mend.

An `rdoc-ref:` is a link that someone meant, and RDoc writes only its text when it can't find the name. Nothing on the page then shows that there was a link, so `LinkNotes` notes a `MissingReference` where RDoc looks up the name. With `warn_missing_rdoc_ref: false` in a version's options, its maintainer has said that such names are fine there, such as those of classes in another gem, so nothing is noted (#246). The option comes from the run and not from RDoc's formatter, because `AnotherPage` turns the formatter's warning off, so that each warning prints once. A class's name without `rdoc-ref:` can be an ordinary word, so the check says nothing when RDoc doesn't find one. When RDoc finds it, only a heading after it can be wrong, so `HeadingNotes` notes the link of such a name only when it has a heading.

**An image counts where a reader would see a broken picture** (#153): the `src` of an `<img>`, and each address of a `srcset`. A `cite` or a `longdesc` doesn't, because browsers hardly show either. Neither does a video, unless it's outside the project's root or in a hidden file, which the build never publishes.

- **An image needs a file,** so an `Image` that leads to a folder is broken, where a link would lead to the folder's index.
- **RDoc drops the image that it makes of a link.** For `{the menu}[menu.png]`, its `gen_url` returns an `<img>`, and `handle_TIDYLINK` then writes only "the menu" (RDoc 8.1.0, checked 2026-12-31). No reader sees a broken picture there, so `LinkNotes` leaves it out. It notes what `gen_url` returns for `link:menu.png`, which RDoc does write.
- **What the check reads wrong, the copy of files reads wrong too,** and an image that a browser would find is then missing from the site. A browser splits a `srcset` only at a comma after an address or its descriptors, as in `a.png 1x,b.png 2x`, and ignores spaces around a URL and line breaks in it (checked 2026-12-31 in the HTML and URL Standards). `Srcset` and `SingleUrl` follow that.

A link off the site is skipped, so the check never makes a network request. The check and the copy of linked files read a URL the same way, so they agree on where it leads. selma reads what a `<noscript>` holds as text, as a browser with scripting on does, so RDoculous reads that text again as HTML for readers without scripts.

Trap: a page that no run noted, such as a folder's index, has no anchors, so a link to an id on it counts as broken.

## What it doesn't do

- It keeps nothing between builds but the site. In a set, that includes [what the site says about its gem](#publishing). Every build rebuilds every version, so that a new RDoculous reaches them all.
- It doesn't excuse a broken link or image in an old release, though a release can't change. Such a fault stops every build until the settings leave the file out or turn the check off.
- It doesn't order the sidebar's pages by title, but by their files' paths.
- It doesn't search, or link, from one gem of a set to another.
- It doesn't add anything to the search, which is Aliki's and finds only classes, modules, constants, and methods. A reader finds guides and source files in the sidebar.
- It doesn't color the source on a file's page, except Ruby.
- It doesn't put the source code of methods in a page's Markdown file, which [links to it](#links-to-source) instead. The code would add 38% to the Markdown of RuboCop 1.93.0 and about 47% to that of RDoc 8.1.0 (checked 2026-12-22).
