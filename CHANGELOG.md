# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-12-31

### Changed

- From this release on, a breaking change raises the major version.

## [0.18.0] - 2026-12-31

### Changed

- **Breaking:** A build stops at each image whose file isn't on your site, in every version, as it does at a broken link. It prints the page and the image's address, as in "trunk/README_md.html shows ./images/menu.png, which leads nowhere". Before, readers saw a broken picture, and the build said nothing. Correct the address, or commit the file. You can't change an image in a release, so leave out its page with [`exclude`](docs/reference/settings.md#exclude), leave out that release and older ones with [`oldest-version`](docs/reference/settings.md#oldest-version), or turn off the check of links and images with [`check-links #false`](docs/reference/settings.md#check-links). [How to fix a build that stops](docs/how-to/fix-a-build-that-stops.md#shows--which-leads-nowhere) has the usual causes, and [which images count](docs/how-to/fix-a-build-that-stops.md#what-counts-as-an-image).

### Fixed

- Every image of a `srcset` shows when its commas have no space after them, as in `<source srcset="menu.png 1x,menu-large.png 2x">`. Before, the file of the second image wasn't on the site.
- A link or an image in raw HTML can have spaces or line breaks around its address, as in `<img src="menu.png ">`. Before, such an image didn't show, and the build stopped at such a link.
- A build no longer stops at a link in RDoc's markup to an image that is outside [the project's root](docs/reference/settings.md#the-projects-root) or in a hidden file, such as `{the logo}[../../logo.png]`. RDoc writes only its text, "the logo", so the page doesn't show the image.

## [0.17.4] - 2026-12-31

### Added

- RDoculous is on [RubyGems.org](https://rubygems.org/gems/rdoculous). `gem install rdoculous` installs it on every system that it has an app for, and a project can have it in its `Gemfile`. The gem is the same app as in the archives, with its Ruby and its RDoc inside, and it doesn't add another gem to your bundle. [How to install RDoculous](docs/how-to/install-rdoculous.md) has the versions of RubyGems and Ruby that it takes.

### Fixed

- Trunk isn't on your site when it has nothing to document, as in an empty folder, and the build prints "leaving out trunk, which has nothing to document". Before, the front page and the version switcher led to a `trunk/index.html` that wasn't there.
- When no version on your site has docs, the front page and `llms.txt` say "There are no docs yet." RDoculous writes that page itself, also when you have a [`version-index`](docs/reference/settings.md#version-index) template.
- With [`root`](docs/reference/settings.md#root) `latest` or `trunk`, the front page is at the site's root when no docs go there. Before, the site's address opened nothing.
- `latest/` has the docs of the highest prerelease when neither trunk nor a release that isn't a prerelease has docs.
- When a reader changes the color scheme on one page and goes back to an earlier one with the browser's Back button, the earlier page has the scheme that they chose, in every theme. Before, it could still show the other one.
- The gem's page on RubyGems.org says that on Windows, RDoculous needs Windows 11 or later. Before, it said "Windows on x64 or ARM64".

## [0.17.3] - 2026-12-31

### Fixed

- In a Markdown file, an image keeps its alternative text when that has a web address in it, as in `![Join the chat at https://example.com/chat](badge.png)`. Before, the image on the page had no alternative text, so a screen reader had nothing to say for it.

## [0.17.2] - 2026-12-30

### Fixed

- An option in `RDOCOPT` that a site can't follow, such as `--ri`, `--encoding ISO-8859-1`, or `--dry-run`, no longer stops a build or leaves it without a site. The build leaves it out, and prints a line that says which and why, once for all versions. [Options in `RDOCOPT`](docs/reference/rdoc-options.md#options-in-rdocopt) lists them.
- An option or a value in `RDOCOPT` that RDoc refuses, such as `--format nope` or `--exclude [`, stops the build with "RDoc refuses an option in RDOCOPT" and RDoc's reason. Before, the build ended with a Ruby backtrace.
- An option in `RDOCOPT` that ends `rdoc` before it reads a file, such as `--help` or `--version`, stops the build with status 1 and says that no site was written. Before, the build ended with status 0 without a site.
- An option at the end of `RDOCOPT` that lacks its value, such as `--main` or `--title`, is ignored, and the build prints "invalid options:" with it, as `rdoc` does. Before, the option took one of RDoculous's arguments for its value, and `--main` or `--title` there ended a build with a Ruby backtrace.

## [0.17.1] - 2026-12-30

### Changed

- A list's item that starts with a checkbox in raw HTML, such as `- <input type="checkbox" disabled> Design`, keeps its bullet, and isn't drawn as a task. GitHub's file view shows such an item without a box. For a task, write `- [ ] Design`.

### Fixed

- A checkbox in raw HTML that comes after other words in a list's item is in its place in the sentence, in every theme. The item keeps its bullet. Before, in the default theme the box covered the words before it, and in folio and kumiko the item's first line started where its bullet belongs.

## [0.17.0] - 2026-12-30

### Changed

- **Breaking:** A file whose name ends in `.markdown`, such as `README.markdown`, renders as GitHub renders it, as a `.md` file does, in every version of your site. Before, RDoc's Markdown rendered it. Its page keeps its address, and links to its headings still work. Alerts, task lists, emoji, math, diagrams, and the rest of [what works in a Markdown file](docs/reference/markdown.md#what-works) now work in it. What only RDoc's Markdown has no longer does:
  - The name of a class or method is plain text.
  - An `rdoc-ref:` or `link:` link leads nowhere and an `rdoc-image:` image doesn't show, and the build doesn't stop at them. Write the path of the file instead.
  - A definition list, an inline footnote such as `^[A note.]`, and a `word[address]` or `{text}[address]` link show as their text.
  - Raw HTML loses what GitHub removes, such as `<script>`, `<iframe>`, `style`, handlers, and classes.
  - A link to a footnote by RDoc's id, such as `#foottext-1`, stops the build. Link to the text that has the footnote's mark instead.
- A sidebar `section` with a `path` gives a page to every `.markdown` file that it covers, and `with-files="markdown"` no longer shows such a file's source.

### Fixed

- A sidebar `section` with a `path` gives a page to a file whose name ends in `.md` with capitals, such as `test/README.MD`, as it does to one that ends in `.md`. Before, such a file had a page only when RDoc or another setting chose it. With `with-files="MD"`, the page is now rendered as Markdown, and before, it showed the file's source.

## [0.16.1] - 2026-12-30

### Added

- Each release from 0.16.0 on has RDoculous as gems too, among the files on its page on GitHub and in its `SHA256SUMS`. There's one for each system that the release has an app for, with the app and its Ruby inside, and one for other systems, such as `rdoculous-0.16.0.gem`, which has no app and stops the installation with the reason. To install a gem, download the one for your system and give its file to `gem install`, as in `gem install ./rdoculous-0.16.0-arm64-darwin.gem`.

### Fixed

- The gems on a release's page on GitHub give AGPL-3.0-or-later, RDoculous's license, as their license. Before, they gave "AGPL-3.0-or-later AND MIT AND MIT-0". Their description says that the documentation is under CC BY-SA 4.0, and that each gem also has Ruby and other projects' work inside, with their licenses.
- The description of those gems no longer says that RDoculous works whatever Ruby your project uses, which isn't so on Windows before Ruby 3.1. It gives the systems, versions of glibc, and Rubies on Windows that the gem works with, the RubyGems that a project with the gem in its `Gemfile` needs on Linux, the disk space that the gem takes, and that RDoculous needs Git. It also links to the documentation and the forum.
- The app, in a release's archives and gems, has notices that it lacked and that licenses ask for. `app/LICENSE-gems.txt` has those for the Silk Icons by Mark James in RDoc, and for the settings and comments of Sanitize in selma. `app/LICENSE-crates.txt` adds those for other projects' work in the crates onig_sys, dtoa, zmij, and miette.

## [0.16.0] - 2026-12-30

### Added

- One build makes a site for each gem of a repository that holds several, and a list that leads to them. Write the [`gems`](docs/reference/settings.md#gems) setting in the settings file at the root, with patterns such as `gems/*`, and run `rdoculous build` there. Each folder that they cover and that has a settings file gets a site with that gem's docs, for trunk and for its releases. What the gems share, such as a theme and a style sheet, you write once. [RDoculous's workflow for GitHub Pages](docs/how-to/document-several-gems.md#to-github-pages) publishes the list and every site, and `rdoculous build` in a gem's folder builds that gem alone, with the shared settings. [How to document a repository that holds several gems](docs/how-to/document-several-gems.md) has the steps, also for moving from a script that builds them one at a time.
- The [`gem-index`](docs/reference/settings.md#gem-index) setting takes [a template of yours for the list of gems](docs/reference/front-page-template.md#the-list-of-gems).
- [`rdoculous build --jobs N`](docs/reference/command.md#--jobs-n) chooses how many gems are built at once. By default, it's as many as your computer has processors, and each takes memory.
- [`rdoculous build --keep-going`](docs/reference/command.md#--keep-going) writes the sites of the gems that build when others fail. A gem that failed keeps the site that it had in the output folder, and the build still exits with 1.

### Changed

- The color scheme that a reader chooses with the button on a page counts on every site at the same host that this version builds, such as all those at `you.github.io`, whichever project and [theme](docs/reference/settings.md#theme) each has. So a choice made on another project's site there counts on yours. Before, a choice didn't count between a site with `aliki`, the default theme, and one with `folio` or `kumiko`.
- In `folio` and `kumiko`, a reader's choice of a color scheme stays until they press the button again, also when it's the scheme that their system has. Before, such a choice was forgotten, and the pages changed again when the system did.
- **Breaking:** In a Git repository, when you build a folder that has a settings file, RDoculous also reads the settings files in the folders above it, up to the repository's root, to find out whether the folder is one of several gems. When one of them isn't KDL, or isn't UTF-8 text, the build stops and prints its path. Before, the build didn't read them. Correct that file, or give your settings with [`--config`](docs/reference/command.md#--config-file).

## [0.15.2] - 2026-12-30

### Fixed

- In the Markdown copy of a page, the second meaning of a term in a list, written as another line that starts with `:`, no longer starts with a stray colon.
- In the Markdown copy of a page, the letters of a list go on with `aa` after `z`, as on the page.

## [0.15.1] - 2026-12-30

### Security

- **The Markdown copy of a page could keep a link that runs a script, such as a `javascript:` URL, in RDoculous 0.9.2 to 0.15.0.** The page left the link out, and a copy is text, so nothing ran on your site. A program that shows Markdown without cleaning it, where someone pasted such a copy, had a link that runs.
  - **What to do:** build again with this version, which writes the copies of old releases too, and replace the whole site on your web server.
  - A copy also leaves out the other links that the page of a Markdown file leaves out, such as `ftp:` ones, and keeps their text.

## [0.15.0] - 2026-12-30

### Removed

- **Breaking:** A build no longer handles a file of yours at the address of a page's Markdown copy, such as a `guide_md.md` beside `guide.md`. Your file is still there, but the build doesn't print which page has no copy, and the page's **View as Markdown** and **Copy as Markdown** now use your file. To give the page its copy back, rename your file.
- The list of texts that only look like links and lead nowhere, such as `row[i]` and `Shop@my-branch`, which a build printed after "RDoc made links of these". A build stops at the same broken links as before. Your site still has each such text as `rdoc` writes it, and [you can keep RDoc from linking it](docs/how-to/fix-a-build-that-stops.md#when-the-build-works-but-the-site-is-wrong).

## [0.14.1] - 2026-12-28

### Changed

- Outside a Git repository, a build copies your whole folder into a temporary one, and RDoc reads it there. So it needs as much free disk as the folder takes up, and takes some seconds longer when the folder has tens of thousands of files, such as in a `node_modules`.

### Fixed

- RDoc's options in the `RDOCOPT` environment variable [choose the files and the main page](docs/reference/rdoc-options.md#options-in-rdocopt) as they do with `rdoc`. Before, a build with `RDOCOPT="--exclude vendor"` ended with a Ruby backtrace, and `--main`, `--no-skipping-tests`, and `--no-apply-default-exclude` had no effect.
- With `--quiet` in `RDOCOPT`, a build doesn't print RDoc's counts, as `rdoc` doesn't. It still prints its progress and its errors.
- With `--title` in `RDOCOPT`, the pages have that title, as with `rdoc`, unless your settings have a [`name`](docs/reference/settings.md#name). Before, it had no effect.
- When RDoc doesn't know an option in `RDOCOPT`, a build prints "invalid options:" with the option, as `rdoc` does. Before, it ignored the option without a word.
- A build leaves out a file whose name the disk can't have, such as `docs/ready?.md` on Windows, also when a `section` of the settings covers it. Before, the build ended with a Ruby backtrace.

### Security

- **RDoculous 0.2.0 to 0.14.0 could keep a script that is hidden in the raw HTML of a `.md` file, and it ran for everyone who opened the page.** They removed scripts and handlers such as `onclick`, but missed those that come after `<![CDATA[` in or after an `<svg>` or a `<math>`.
  - **Who is affected:** you, if someone you don't trust could change a `.md` file on your site, as with a pull request that you merged without reading its raw HTML. An old release on your site counts too.
  - **What to look for:** `<![CDATA[` in your `.md` files, outside code. `git grep -nF '<![CDATA[' HEAD $(git tag) -- '*.md'` lists each place, with its release.
  - **What to do:** build again with this version, which cleans the pages of old releases too, and replace the whole site on your web server. If you found a script, it could read and change whatever a reader's browser keeps for your site's address, such as a sign-in.

## [0.14.0] - 2026-12-27

### Changed

- When a folder in the output folder is a symbolic link, a build writes into the folder that it leads to, as `rdoc` does. Before, the build stopped with "File exists".
- On Windows, a build stops at once when another program has a file of the old site open and doesn't let others write to it, even for a moment, as `rdoc` does. Before, it waited up to 10 seconds for the program. [How to fix a build that stops](docs/how-to/fix-a-build-that-stops.md#couldnt-put-the-site-in-place) says what to do, and the message no longer does.

### Removed

- The list of folders and files whose names differ only in case, which a build printed on a disk that ignores case, as on macOS and Windows. A site that you build there can lose pages on a server that tells case apart, as with `rdoc`, so [build the site that you publish on Linux](docs/reference/site.md#disks-that-ignore-case).

### Fixed

- On Windows, a build finishes when another program has a page of the old site open and lets others write to it, as a program written in Ruby does. The page gets its new text, as with `rdoc`. Before, the build stopped with "couldn't put the site in place: Permission denied".

### Security

- **RDoculous 0.8.0 to 0.12.4 and 0.13.0 could publish a private hidden file, such as `.env`, when a symbolic link in your project leads to it.** Outside a Git repository, they put the file on the site under the link's name, though this isn't one of [the cases in which a hidden file is there](docs/reference/site.md#hidden-files).
  - **Who is affected:** you, if you built a folder outside a Git repository, or without Git on your `PATH`, and a symbolic link in the folder leads to a hidden file in it, as when `settings.txt` leads to `.env`. On Linux and macOS, `find . -type l -exec ls -l {} +` lists the links. A build of a Git repository skips symbolic links, so its site isn't affected.
  - **What to look for:** a page with the link's name, such as `trunk/settings_txt.html` for `settings.txt`, or a copy of the file with that name, such as `trunk/logo.png`. A copy is there when one of your pages links to that name or shows it, or when the link is in a folder of `static_path`. For a link that ends with `.rb`, look for the pages of the classes in the file. `latest/` can have the same pages and copies again.
  - **What to do:** if one of them is private, change any password or key in it. Then delete the output folder, since a build doesn't delete old pages, build again with this version, and replace the whole site on your web server.
  - **What is different now:** RDoculous leaves out a symbolic link that leads to a hidden file, unless the link's path has the same hidden names, as from one file in `.github` to another. The build stops at a link in your text to such a name, and an `:include:` of it finds no file. To put a hidden file's text on a page, give the file's own path in the `:include:`.

## [0.13.0] - 2026-12-27

### Added

- When the disk that you build on ignores case, as on macOS and Windows, and two folders or files of the site differ only in case, the build prints each pair and the versions that it's in. Such a site can lose pages on a server that tells case apart. The build still finishes.

### Changed

- **Breaking:** A build stops at a reference to a heading that its page doesn't have, such as `README@No+such+heading` in a comment. What follows the `@` has to read as a heading, with a capital or a `+`. The build prints the others that lead nowhere, such as `Shop@my-branch` and `Shop@v7`, and any that is written as code, and goes on. To keep RDoc from linking such a text, put a backslash before it, as in `<tt>\Shop@v7</tt>`. When the reference is in an old release, [choose what to give up](docs/how-to/fix-a-build-that-stops.md#when-the-link-is-in-an-old-release).
- The Windows app runs on Ruby 4.1.0, as the Linux and macOS apps do. Before, it ran on a preview of Ruby 4.1.0.

### Fixed

- On Windows, a build doesn't stop because another program, such as a virus scanner, has a file of the site open for a moment. It waits up to 10 seconds for the file. Before, a build could end with "couldn't put the site in place: Improper link" after all its work.
- When a build [couldn't put the site in place](docs/how-to/fix-a-build-that-stops.md#couldnt-put-the-site-in-place), the message starts with the path of the file that was in the way. On Windows, it also says what to do when another program keeps the file open.
- In folio and kumiko, a task inside another item of a list is indented under that item's text, as a bullet is. Each further line and paragraph of a task starts where the text of its first line does. Before, the boxes of a task and its subtasks were below each other, and the second line of a long task started under its box. In folio, a checked box was also lower than an open one.
- In kumiko, the box of a guide, a README, or a folder's index is as wide as fits the window, up to its width on a large one, even when all its lines are short. Before, on a window up to 760 pixels wide, it was only as wide as its longest line, and with long lines, it could be wider than on a large one.

## [0.12.4] - 2026-12-27

### Fixed

- The front page of your site has the color scheme that a reader chose with the button on a version's page, in folio and kumiko too, and it still has it after the Back button. Without a choice, it follows the reader's system, also with scripts off and where the browser lets a page store nothing. Before, folio and kumiko ignored the choice, and the default theme's front page kept the scheme of the reader's first visit and stayed light where it couldn't run or store anything. In the default theme, a version's page still stores the scheme that it first shows, as with `rdoc`, and the front page then has that one. A template of yours with the loop over `scheme_scripts` gets this without a change.

## [0.12.3] - 2026-12-27

### Fixed

- In the default theme, the front page of your site is dark when the version pages are, such as when the reader's system has a dark color scheme. Before, it stayed light. If you have [a template for the front page](docs/reference/front-page-template.md), add its loop over `scheme_scripts` to get the same.
- In a task list with blank lines between its items, each checkbox is on the line where its text starts, as on GitHub. Before, it was on a line of its own, above the text. There, the checkbox is now inside the item's first `<p>`, so a style sheet of yours that selects it as a child of its `<li>` has to select it in the `<p>` too.
- In folio and kumiko, a window 320 pixels wide shows all of the front page's text. Before, folio cut off the word "documentation" in the heading, and both cut off a long name of a project or a version. A template of yours gets this too, when it links `style_sheets` and keeps the `rdoculous-front-page` class on its `<body>`.
- A release with nothing to document, such as the tag of a commit from before your project had a README or any code, isn't on your site, and the build prints that it leaves it out. Before, the release had a folder without an `index.html`, and the front page and the version switcher led to it.

## [0.11.2] - 2026-12-27

### Added

- A `section` of the settings can have `reference=#false`, which keeps the classes in the files that it covers out of the API reference, in every version. The files' pages stay, those that `with-files` gives them too.

### Fixed

- The page of a class such as `Docs::Index` is on the site when your project has pages in `docs/`, also when you build on macOS or Windows. The index of the folder is at `docs/index.folder.html` then, and a link to `docs/` leads to it. Before, on a disk that ignores case, the index replaced the class's page, and nothing said so.
- A build doesn't stop at text that looks like a link in a file of plain text, such as `ENV['PORT']` in a `Gemfile`, which RDoc reads as the word "ENV" with a link. Such a file has a page when you build a folder outside a Git repository, or when it's a README such as `README.adoc`. Links in Markdown, in comments, and in files called `README` or that end with `.rdoc` or `.txt` count as before.
- A method keeps its type when its signature in `sig/` doesn't get docs, as with `rdoc`, such as with `exclude "sig"`. The signature still doesn't add a class, a method, or a comment. Before, the method lost its type.
- A build prints each of RDoc's warnings once. Before, it printed them twice for the latest version when the settings had a `canonical-root` or a `root` other than `index`, and for a page whose Markdown file a file of yours replaces.
- In the default theme's header, your project's name has the size that it has with `rdoc`. Before, it was smaller, however short it was. A name too long for one line still wraps, onto two lines, or three on a window narrower than 1024 pixels.
- In the default theme, "On This Page" has the text of each heading alone, as with `rdoc`. Since 0.10.4, it had the member's name before a heading from a member's comment, as in "#open: Example". On a page without headings, it is there without entries, as with `rdoc`, where it was missing.
- Raw HTML in a comment in Markdown is on the page as `rdoc` writes it, also when a browser could read it in more than one way, such as a `<script>` after an open `<frameset>`. The build says that it can't check the links in such HTML. Before, it stopped the build.
- Outside a Git repository, a hidden file that a `.document` file lists, such as `.github/NOTES.md`, has docs, and an `:include:` puts in the text of a hidden file, as with `rdoc`. The settings `style-sheet` and `version-index` can take a hidden file there too, such as `docs/.front-page.html.erb`. Before, RDoculous didn't find hidden files there.
- A build ends with how many files, classes, and methods trunk has, and how much of them is documented, on standard output, as `rdoc` does. Before, it didn't print these counts.
- In a comment or an `.rdoc` file, an address that starts with `/` leads to the file at that path from your project's root, when your project has it, so `rdoc-image:/docs/chart.png` shows that image from any class. In 0.11.0, a browser looked for it at the root of your website, so the image was missing. An address without such a file, such as `{About us}[/about.html]`, still leads there, as with `rdoc`.

### Security

- **RDoculous 0.11.1 could publish a private hidden file, such as `.env`.** When it built a folder outside a Git repository, it copied a hidden file to the site for a link or an image that led to the file, such as `[settings](.env)` in a README, and for text such as `ENV[.env]` in a comment or a `Gemfile`, which RDoc reads as a link. If you built a site of such a folder with 0.11.1, look for files in it whose name or folder starts with a dot, take them off your web server, and change any password or key in them. Sites of Git repositories, and those that another version built, aren't affected. The build now stops at such a link and says why. In a file of plain text, such as a `Gemfile`, it leaves the hidden file out and goes on. A hidden file is on a site only when a `.document` file lists it, or [your options or settings have its name](docs/reference/site.md#hidden-files).
- **RDoculous 0.11.1 could also publish a private hidden file that a `section` of the settings covers.** Outside a Git repository, `with-files` gave a page to each hidden file of its types that the section covered, though the file's name wasn't in the settings. With `path="config/**" with-files="json"`, `config/prod/.keys.json` had one. A section without a `path` gave one to such files in any folder.
  - **Who is affected:** you, if you built a folder outside a Git repository with 0.11.1 and `with-files` in the settings. Sites of Git repositories, and those that 0.11.0 or an earlier version built, aren't affected.
  - **What to look for:** pages on your site whose name, or whose folder's name, starts with an underscore, such as `config/prod/_keys_json.html`. Each has a copy that ends with `.md` beside it.
  - **What to do:** if one of them is private, change any password or key in it. Then delete the output folder, since a build doesn't delete old pages, build again with this version, and replace the whole site on your web server.
  - **What is different now:** `with-files` gives a hidden file a page only when [the section's pattern has the file's hidden names written out](docs/reference/settings.md#patterns), as `.config/**` has for `.config/shop.rb`. The build stops at a link to a hidden file that has none.

## [0.12.2] - 2026-12-27

### Fixed

- A link in the sidebar or in a folder's index leads to its page whatever the file is called. Before, it led nowhere when the file's path had a `?` or `#`, as in `docs/ready?.md`, and could lead nowhere with a `%`. So could the link in the index's Markdown copy.
- A link in your text to a file whose path has a `?` or `#`, such as `[Are you ready?](docs/ready%3F.md)`, leads to the file's page, as with `rdoc`. Before, the build stopped at it, as at a link that leads nowhere. The same goes for `rdoc-ref:docs/c#.md`, and for the links and images of a main page in a folder with such a name.
- The canonical address of a page leads to it whatever its file is called, as `https://example.com/docs/trunk/docs/ready%3F_md.html` does to the page of `docs/ready?.md`. Before, it led nowhere when the file's path had a `?`, `#`, or `"`, and it had a space or a `%` without an escape.
- A site has the same releases whatever your Git configuration is. Before, with `column.ui` or `column.tag` set to `always`, a build left out some or all of your releases without saying so.
- In folio, and on a class's page in kumiko, code, a table, or a diagram in a list is as wide as it can be outside the list, less the list's indent. Before, it was no wider than the list's text, so a long command in a numbered step scrolled sideways beside empty space.

### Security

- **RDoculous 0.11.1, 0.12.0, and 0.12.1 could publish a private hidden file that a `section` of the settings covers.** Outside a Git repository, they gave the file a page, though its name wasn't in the settings. 0.12.0's changelog said that a hidden file is on a site only when a `.document` file lists it or your options or settings give its path. That was wrong for a `section` and a `group`.
  - **Who is affected:** you, if you built a folder outside a Git repository with a `section` or a `group` in the settings. In 0.12.0 and 0.12.1, `path="docs"` gave a page to `docs/.draft.md`, as to any Markdown or RDoc file. In all three, `with-files` gave one to each hidden file of its types that the section covered, such as `.json` or `.rb`, and without a `path`, in any folder. 0.12.1 did so for every type, `.yml` included, as with `config/prod/.secrets.yml` for `path="config/**" with-files="yml"`. Sites of Git repositories aren't affected.
  - **What to look for:** pages on your site whose name, or whose folder's name, starts with an underscore, such as `docs/_draft_md.html`. Each has a copy that ends with `.md` beside it, and its title is in the sidebar and in `llms.txt`.
  - **What to do:** if one of them is private, change any password or key in it. Then delete the output folder, since a build doesn't delete old pages, build again with this version, and replace the whole site on your web server.
  - **What is different now:** a `section` or a `group` gives a hidden file a page only when [its pattern has the file's hidden names written out](docs/reference/settings.md#patterns), as `.github/**` has for `.github/notes.md`. The build stops at a link to a hidden file that has none.

## [0.12.1] - 2026-12-27

### Fixed

- `with-files` gives a page to each file of the types it lists, `.erb`, `.yml`, and `.svg` files included. Before, the build skipped files of the types that RDoc drops, without saying so. A link to such a file leads to its page. A page that shows it, such as with `![logo](docs/logo.svg)`, has a copy of the file, and so does a link in raw HTML in a comment. Before, the build stopped at such a link to a file that had a page, such as a `.rb` file, as at a link that leads nowhere. For a file whose bytes aren't text, the build leaves out the page and names the file.
- In a Markdown file, an `id` of raw HTML that starts like a footnote's, with `fn-` or `fnref-`, gets the `user-content-` prefix, as other ids do and as on GitHub, and a link on the page to it follows. So beside a footnote with the id `fn-1`, raw HTML can have `id="fn-1"` too, and each link leads to its own. Before, the `id` stayed as written, and links to the two led to whichever came first. The address of such an element on your site ends in `#user-content-fn-1`, and before, in `#fn-1`.

## [0.12.0] - 2026-12-27

### Changed

- **Breaking:** In a Git repository, each version of your site has docs of [the files that `rdoc` documents](docs/reference/site.md#files-that-get-pages). Before, it had the README, the Markdown and RDoc files at the project's root and in `doc/` and `docs/`, the Ruby files in `lib/`, and the signatures in `sig/`, whatever a `.document` file or the `exclude` in `.rdoc_options` said.
  - **What joins your site:** the classes in Ruby and C files in any folder, such as `app/`, `ext/`, and `examples/`, and a page for each Markdown file in any folder and for each other text file, such as `LICENSE`, `Rakefile`, or a `.js` file. A link to such a file leads to its page, and before, to a copy of it. To leave files out of every version, add them to `exclude` in the settings, as in `exclude "Gemfile*" "Rakefile" "bin" "ext" "vendor"`. Code of other projects, such as in `vendor/`, can be most of what joins. From your next release on, a `.document` file can list the files that have docs instead. [How to keep files out of your docs](docs/how-to/keep-files-out.md) has both.
  - **What leaves your site:** files in folders called `test` or `spec`, such as `lib/shop/test/`, files that a `.document` doesn't list, and files that `exclude` in `.rdoc_options` matches. The README stays. To have the page of a Markdown or RDoc file back in every version, add a `section` whose `path` covers it. To have the classes of a file in such a folder back from your next release on, list it in a `.document` at the project's root, as `lib/shop/test/*.rb`, beside everything else that has docs.
- **Breaking:** The classes in a file that `with-files` gives a page are in the API reference as well, as with `rdoc`, unless the file is one that RDoc leaves out, such as a test. Before, they were there only for files in `lib/` and `sig/`. To keep an example's page and leave out its classes, as before, add `reference=#false` to the section, as in `section "Examples" path="examples/**" with-files="rb" reference=#false`.
- **Breaking:** A build stops at an `rdoc-ref:` whose name RDoc can't find, such as `rdoc-ref:Shop::Till` without a class of that name, as at any other link that leads nowhere. Before, RDoc printed a warning, and the build went on. Correct the name, or see [what to do about an old release](docs/how-to/fix-a-build-that-stops.md#when-the-link-is-in-an-old-release). If your docs give the names of classes in another gem, `warn_missing_rdoc_ref: false` in a version's `.rdoc_options` turns off both the warning and the stop for that version. A build also stops at an `rdoc-ref:` without braces to a heading that isn't there, such as `rdoc-ref:README@Nowhere`.
- Outside a Git repository, `exclude` in `.rdoc_options` matches a file's path from the project's root, not its whole path on your computer, so `exclude: [tmp]` doesn't leave out a project that is in `/tmp`. The README has a page also when no `.document` lists it.

### Fixed

- A footnote in a Markdown file can have a name, such as `[^issue]`, as on GitHub. Before, a build stopped at it, as at a link that leads nowhere, unless the name started with a digit.
- A build leaves out a file whose lists nest too deep for RDoc, and names it, as it does with a file that RDoc can't parse. RDoc can read such lists in a long AsciiDoc file, and `rdoc` then stops with "stack level too deep". The Markdown copy of a page whose lists nest too deep for Markdown has a link to the page in place of its text. Before, each of them ended the build with a Ruby backtrace.
- A build doesn't stop at code in a comment or an `.rdoc` file that RDoc makes a link of, such as `row[i]` or `ENV['PORT']`. It prints the texts that lead nowhere, each once with a page that has it, says how to write them as code, and goes on. `{text}[target]` counts as a link whatever its target is, and `word[target]` only when the target is a URL, or a file's path or name with its extension, such as `docs/guide.md`. A web address without `https://` by itself in the text, such as `www.example.com`, doesn't count either. `check-links #false` turns off these lines too.
- In a gem's folder, a link in RDoc's `link:` scheme to a file elsewhere in the repository, such as `link:../../CONTRIBUTING.md`, leads to it on GitHub, GitLab.com, or Codeberg, as other links do. Before, it stopped the build as a link that leads nowhere.
- In a Markdown file, the `id` or `name` of raw HTML with the class `legacy-anchor` gets the `user-content-` prefix, as on GitHub, unless it is on an `<a>`. Before, an element such as `<div class="legacy-anchor" id="search">` kept the id as written.

### Security

- **RDoculous 0.11.1 could publish a private hidden file, such as `.env`.** When it built a folder outside a Git repository, a link or an image that led to a hidden file, such as `[settings](.env)` in a README, copied the file to the site. So did text such as `ENV[.env]` in a comment or a `Gemfile`, which RDoc reads as a link. If you built a site of such a folder with 0.11.1, look for files in it whose name or folder starts with a dot, take them off your web server, and change any password or key in them. Sites of Git repositories, and those that another version built, aren't affected. The build now stops at such a link and says why. A hidden file is on a site only when a `.document` file lists it or your options or settings give its path.

## [0.11.1] - 2026-12-27 [YANKED]

### Added

- A `section` of the settings can have `reference=#false`, which keeps the classes in the files that it covers out of the API reference, in every version. The files' pages stay, those that `with-files` gives them too.

### Fixed

- The page of a class such as `Docs::Index` is on the site when your project has pages in `docs/`, also when you build on macOS or Windows. The index of the folder is at `docs/index.folder.html` then, and a link to `docs/` leads to it. Before, on a disk that ignores case, the index replaced the class's page, and nothing said so.
- A build doesn't stop at text that looks like a link in a file of plain text, such as `ENV['PORT']` in a `Gemfile`, which RDoc reads as the word "ENV" with a link. Such a file has a page when you build a folder outside a Git repository, or when it's a README such as `README.adoc`. Links in Markdown, in comments, and in files called `README` or that end with `.rdoc` or `.txt` count as before.
- A method keeps its type when its signature in `sig/` doesn't get docs, as with `rdoc`, such as with `exclude "sig"`. The signature still doesn't add a class, a method, or a comment. Before, the method lost its type.
- A build prints each of RDoc's warnings once. Before, it printed them twice for the latest version when the settings had a `canonical-root` or a `root` other than `index`, and for a page whose Markdown file a file of yours replaces.
- In the default theme's header, your project's name has the size that it has with `rdoc`. Before, it was smaller, however short it was. A name too long for one line still wraps, onto two lines, or three on a window narrower than 1024 pixels.
- In the default theme, "On This Page" has the text of each heading alone, as with `rdoc`. Since 0.10.4, it had the member's name before a heading from a member's comment, as in "#open: Example". On a page without headings, it is there without entries, as with `rdoc`, where it was missing.
- Raw HTML in a comment in Markdown is on the page as `rdoc` writes it, also when a browser could read it in more than one way, such as a `<script>` after an open `<frameset>`. The build says that it can't check the links in such HTML. Before, it stopped the build.
- Outside a Git repository, a hidden file that a `.document` file lists, such as `.github/NOTES.md`, has docs, and an `:include:` puts in the text of a hidden file, as with `rdoc`. The settings `style-sheet` and `version-index` can take a hidden file there too, such as `docs/.front-page.html.erb`. Before, RDoculous didn't find hidden files there.
- A build ends with how many files, classes, and methods trunk has, and how much of them is documented, on standard output, as `rdoc` does. Before, it didn't print these counts.
- In a comment or an `.rdoc` file, an address that starts with `/` leads to the file at that path from your project's root, when your project has it, so `rdoc-image:/docs/chart.png` shows that image from any class. In 0.11.0, a browser looked for it at the root of your website, so the image was missing. An address without such a file, such as `{About us}[/about.html]`, still leads there, as with `rdoc`.

## [0.11.0] - 2026-12-27

### Added

- The `tags` setting says which Git tags are your releases, with `*` where the version goes, as in `tags "shop-cart/v*"`, so a repository can tag releases by another form than `v1.2.0`. A project whose tags changed form can give several. The site calls each release `v` and its version, whatever its tag, and links on the repository's host use the whole tag. Without the setting, releases are the tags of `v` and a version.
- A release has an app for macOS 26 and later on Apple silicon, `rdoculous-arm64-darwin.tar.gz`, as releases up to 0.9.2 had. [How to install RDoculous](docs/how-to/install-rdoculous.md) has the commands. If your project installs RDoculous with mise and gives each platform's archive, add `macos-arm64 = { asset_pattern = "rdoculous-arm64-darwin.tar.gz" }`.
- In a gem's folder, a link in the docs to a file or folder elsewhere in the repository, such as `../../CONTRIBUTING.md`, leads to it on GitHub, GitLab.com, or Codeberg, at the tag or commit of the page's version. It does in Markdown, in RDoc's markup, and in the pages' Markdown files. When the repository doesn't have the file at that commit, or its remote is on another host, the link stops the build. So does an image from outside the gem's folder.

### Changed

- **Breaking:** In a Git repository, `rdoculous build` builds the project of the nearest folder with a `.config/rdoculous/config.kdl`, from the current folder up to the repository's root, so a repository that holds several gems can have a docs site for each. That folder is the project's root in every version: each path in the settings starts there, also with `--config`, and RDoculous never publishes a file from outside it. A release whose commit doesn't have the folder isn't on the site, and the build prints which one it leaves out. When no folder has the file, the project is the whole repository. Before, it always was, and the build ignored a settings file in a folder without saying so.
- **Breaking:** In a comment or an `.rdoc` file, a link or an image whose address starts with `/` is as `rdoc` writes it, so `{About us}[/about.html]` leads to that page of your website. Before, it led to a file of your project, and stopped the build when there was none. If a comment shows an image of your project by such an address, as in `rdoc-image:/docs/chart.png`, give the path from the comment's page instead: for `Shop::Cart`, `rdoc-image:../docs/chart.png`.

### Fixed

- Each version's docs have [RDoc's options](docs/reference/rdoc-options.md) from its `.rdoc_options`, as with `rdoc`: `markup`, `visibility`, `hyperlink_all`, `show_hash`, `line_numbers`, `embed_mixins`, `autolink_excluded_words`, `footer_content`, `charset`, and `warn_missing_rdoc_ref`. The pages have its `title`, with the version after it, unless the settings give a `name`, and the docs open with its `main_page`, unless the settings give a `main-page`. Its `canonical_root` is the root of the pages' canonical addresses, with the version's folder after it, unless the settings give a `canonical-root`. Trunk's `title` is also the project's name on the front page. Before, RDoculous ignored the file, except for its `exclude` and `apply_default_exclude` outside a Git repository. On trunk, options that RDoc can't read stop the build, as they stop `rdoc`. A release with such options gets RDoc's defaults, and the build says so.
- In a Markdown file, a link in raw HTML leads where the same link in Markdown does, as on GitHub: `<a href="docs/guide.md">` to that file's page, and `<a href="#install">` to that heading. Before, each of them stopped the build as a link that leads nowhere.
- On a main page in a folder, such as `profile/README.md`, a link or an image in raw HTML leads from the file's folder, as on GitHub, and so does the thumbnail of a video. Before, it led from the root of the docs on `index.html`, so a reader saw a broken image there.
- In a Git repository, a file's name can have letters such as "é". Before, a page or a Ruby file with such a name, such as `doc/guía.md`, stopped the build with an error from RDoc, and a link to any other file with such a name counted as broken.
- RDoc's options in the `RDOCOPT` environment variable that choose how links look, such as `--show-hash` and `--hyperlink-all`, apply to every page. Before, the main page at its file's path, such as `README_rdoc.html`, and the Markdown copies of pages didn't follow them.
- A build prints each warning about a link on the main page once. Before, it printed it twice.
- An `:include:` in a comment or an `.rdoc` file puts in the text of any file of your project, as `rdoc` does. Before, the text was missing when the file had no page on the site, such as `MIT-LICENSE`, and the build only printed a warning. Files that you leave out with `exclude` count too, so if a page includes one, its text is on the site. The folders in `rdoc_include` in `.rdoc_options` apply, as with `rdoc`.
- In the default theme, the sidebar has "Classes and Modules" when a version has none, as with `rdoc`. Before, the section was missing.
- In the default theme, the sidebar's section of pages has the id `fileindex-section`, as with `rdoc`, so a style sheet or a script of yours that selects the id works. With `section` settings, the section of the pages that no other section covers has it.
- A link in a comment or an `.rdoc` file to a heading of a Markdown file leads to that heading, as with `rdoc`: `{set up}[docs/guide.md#set-up]` and `docs/guide.md@Set+up`. So does a link from another site with an id that `rdoc` gives the heading, such as `guide_md.html#label-Set+up`. Before, the first stopped the build as a link that leads nowhere, the second led there only with JavaScript, and `label-Set+up` opened the page at its top.

## [0.10.4] - 2026-12-27

### Fixed

- In the folio and kumiko themes, a path under "Defined in" on a class's page breaks after a folder. Before, it broke anywhere, such as in "release.r" and "b".
- In the default theme, the button that copies a block of code is beside the code. Before, it covered the end of a long line.
- In the default theme, "On This Page" gives the member's name before each heading from a member's comment, as in "#open: Example". Before, a class whose methods each have an "Example" had a list of "Example" alone.
- The description that a Markdown page gives search engines and link previews is the words of its first paragraph, with a link's text in the link's place, cut after a whole word when it is over 150 characters. Before, a link, a colon, or a slash in the paragraph cut it into pieces, such as "mise. jdx.", and the page's title could be a part of it.

## [0.10.3] - 2026-12-25

### Added

- Each version's docs, and the `theme/` folder of a site with the folio or kumiko theme, have a `rdoculous-license.txt`. It holds the MIT license that RDoculous's markup, style sheets, and scripts come under, which asks that a copy of them include its text.

### Changed

- RDoculous is under the GNU Affero General Public License, version 3 or later, in place of MIT-0, and its documentation is under CC BY-SA 4.0, in place of CC0. The code examples in the documentation stay free to copy without credit, under MIT-0, and so does the code that RDoc could use. The folio and kumiko themes, and all that RDoculous puts into a site, are under the MIT license, so your site doesn't come under the AGPL. Each file's license is in its header or in `REUSE.toml`. Releases up to 0.10.2 stay under the licenses that they came with.

### Fixed

- A `<picture>` in a Markdown page keeps a `<source>`'s `srcset` when it has an `http` or `https` address, as on GitHub. Before, the page lost the address, so a reader in a dark color scheme saw the picture for a light one. A `srcset` that starts with any other scheme, such as `data:`, is removed, as on GitHub.
- The description that a Markdown page gives search engines and link previews leaves out the file's HTML comments. Before, a page whose file starts with a license header had a description such as "CC-BY-SA-4. How to install Shop".

## [0.10.2] - 2026-12-25

### Added

- `rdoculous --help` says what RDoculous does, describes each command and option, and gives the addresses of the documentation and of the page to report a problem on. `rdoculous build --help` says which files a build reads, that it leaves out changes you haven't committed, which folders `--output` takes, and what `--config` replaces. Before, both listed the commands and options without a word about them.

## [0.10.1] - 2026-12-25

### Added

- Each page has two actions, "Copy as Markdown" and "View as Markdown". Copy puts the page's Markdown file on the clipboard, for a reader to paste into a conversation with an agent. The text starts with the page's address, and its links and images have their whole addresses. View leads to the file. On a window with room for "On this page" beside the text, the actions are over it and stay in view. On a narrower one, they are under the page's title and again after its text. When the page can't be copied, as on a site served over plain HTTP, Copy says so, and View still works. Without JavaScript, a page has View alone, and a page without a Markdown file has neither. The front page has them after the list of versions. In a front page template that you name with `version-index`, write `<%= markdown_actions %>` where you want them, and load the script that copies the page: `<script src="<%= versions.first.folder %>/rdoculous.js" data-libraries="libraries" defer></script>`.

### Fixed

- In the default theme, on a window less than 480 pixels wide, the header of a site with several versions is one row, as on a wider window, when the project's name fits beside the version switcher and the buttons. A longer name has a row to itself over them, as wide as the window, and wraps there instead of between the buttons. Before, the switcher always had a second row, which made the header 108 pixels high in place of 65.
- Raw HTML in a Markdown page, a README included, stays inside the page's text. When the HTML has an end tag without a start tag, such as `</div>` or `</main>`, the page leaves it out, and when an element has no end tag, such as an `<a>` or a `<table>`, the page ends it after the text. Before, an extra `</div>` or `</main>` could end the page's column, so that "On this page" or the index lost its place, and an `<a>` or a `<b>` without an end tag went on into the rest of the page. HTML that a browser reads correctly without an end tag, such as an `<li>`, stays as you wrote it.

## [0.10.0] - 2026-12-25

### Removed

- The "Copy page as Markdown" button and the "View as Markdown" link beside it, on every page, the front page included. Each page keeps its Markdown file and the link to it in the page's head.
- **Breaking:** A release has no app for macOS (`arm64-darwin`), only the apps for Linux and Windows, each on x86_64 and ARM64. On a Mac, keep using the app of [v0.9.2](https://github.com/setdef/RDoculous/releases/tag/v0.9.2), which stays there for download and doesn't get later releases' changes and fixes. The GitHub Pages workflow builds your site on Linux, so a site that it publishes keeps getting new releases.

## [0.9.2] - 2026-12-24

### Added

- On a Markdown page, a link to a video that GitHub hosts, `https://github.com/user-attachments/assets/<id>`, alone in its paragraph is a video player, as on GitHub. The link can be the URL, the URL in angle brackets, or a link with any text, which a browser without video shows. Where GitHub shows a link, such as beside other text or as the text of a list item without blank lines around it, the page shows a link too. A browser loads the video from GitHub as a reader opens the page. RDoculous can't tell a video's URL from an image's or a missing file's, so a page shows a player for those too.
- A `<video>` in a Markdown page's HTML whose `src` is a video that GitHub hosts, `https://github.com/user-attachments/assets/<id>`, stays in the page, with controls and no sound until the reader turns it on, as on GitHub. A browser loads the video from GitHub. Any other `<video>` is removed, and what it holds stays.
- Each page of a version's docs has a Markdown file beside it, for an agent to read, at the same URL with `.md` in place of `.html`: `Cart.html` has `Cart.md`, and `doc/guide_md.html` has `doc/guide_md.md`. A `<link rel="alternate" type="text/markdown">` in the page's head leads to the file. The file has what the page has for its reader, without the header, the sidebar, and the source code of methods. Its first line gives the project and the version. The file of a class or module then lists the signatures of its attributes and methods, with their types when the docs have any, before the description. A link to another page of the docs leads to that page's Markdown file. Text that the page hides, such as an HTML comment, isn't in the file, and a guide's front matter is there as YAML. When your docs link to a file of the project's at the path of a page's Markdown file, your file stays, and the build says which page has no Markdown file. The front page has `index.md`, which leads to the docs of each version. In a front page template that you name with `version-index`, write the link to it yourself: `<link rel="alternate" type="text/markdown" href="index.md">`.
- The first line of a page's Markdown file says when the page isn't the latest release's, so that an agent doesn't take an old version for the latest. In another version's docs, the line gives the latest version and leads to the same page there: `[Shop v1.0.0 documentation](index.md). The latest version is v1.1.0: read [this page for v1.1.0](../v1.1/Cart.md).` When the latest version doesn't have the page, the line says so, and leads to that version's `llms.txt`. On trunk's pages, the line also says that the page documents unreleased code, before your first release too.
- In the Markdown file of a class or module, each method has a link to the lines that define it, such as ``Source: [`lib/cart.rb:12-15`](https://github.com/example/shop/blob/v1.2.0/lib/cart.rb#L12-L15)``. The Markdown file of a page made from a file, such as a guide, has a link to that file after its first line. A release's links lead to its tag, and trunk's to the commit that the docs were built from, so push that commit before you publish the site. RDoculous takes the address from the git remote that your branch follows, or else from `origin`, and leaves out any user name and password in it. It knows repositories on GitHub, GitLab.com, and Codeberg. With any other remote, with none, or for docs built from a folder outside a git repository, the files have no such links.
- Each page has a "Copy page as Markdown" button, which copies the page's Markdown file for a reader to paste into a conversation with an agent. The copied text starts with the page's address, and each link and image in it has its whole address, so the agent can follow them. Beside the button, a "View as Markdown" link leads to the file. The page says whether it copied the file. It can't on a site opened from a folder, or on one served over plain HTTP from another computer, where browsers keep a page from the clipboard. Without JavaScript, a page shows the link alone, and a page without a Markdown file has neither. A front page that your `version-index` template writes has only what the template does.
- Each version's folder has an `llms.txt`, which agents look for to find the pages they need, in the format of [the llms.txt proposal](https://llmstxt.org/). It has the project's name and the version, then a link to the Markdown file of each page, in the sections and the order of the sidebar, then a link to that of each class and module. A page that `hide` leaves out of the sidebar isn't in the file. The site's root has an `llms.txt` that leads to the latest version's and to each other version's, and with `root trunk` or `root latest`, it first lists the pages of the docs at the root. When the project has one gemspec at its root, and the gemspec's `summary` is one string written out, such as `spec.summary = "Sells tea."`, each file has that summary. RDoculous reads the gemspec without running it, so it can't read a summary that Ruby would have to work out, and it ignores a gemspec that `exclude` covers. Each page has a `<link rel="describedby">` that leads to the `llms.txt` that covers it. When your docs link to an `llms.txt` at the root of your repository, the site has your file in place of the version's. In a front page template that you name with `version-index`, write the link to the root's file yourself: `<link rel="describedby" href="llms.txt">`.
- With the `canonical-root` setting in `.config/rdoculous/config.kdl`, you choose the site whose pages a search engine should show, such as `canonical-root "https://example.com/docs/"`. Each page, the front page included, then has a `<link rel="canonical">` and an `og:url` with its address under that root: `trunk/index.html` has `https://example.com/docs/trunk/index.html`, and `latest/index.html` has `https://example.com/docs/latest/index.html`. A build with the setting writes the latest version's docs twice, once for `latest/`, so it takes longer. In a front page template that you name with `version-index`, write the link yourself, from the `canonical_url` local, which is `nil` without the setting.

### Fixed

- The link check judges a link whose URL has a `%` that no two hexadecimal digits follow, or an escape of a byte that isn't UTF-8, such as `%FF`, like any other. RDoc reads the comment `Reads row[i%size].` as such a link, to `i%size`. When it leads nowhere, the build stops with the page and the link, and with `check-links #false` the build goes on. Before, it stopped the build with either setting, with an error such as `invalid %-encoding (i%size)`.
- When a page repeats a link that leads nowhere, the link check reports it once, not once for each time the page has it.

## [0.9.1] - 2026-12-22

### Fixed

- With `theme folio`, images that follow each other in a paragraph, such as a README's row of badges, sit side by side while they fit, as on GitHub. Before, each image started a line.

## [0.9.0] - 2026-12-22

### Changed

- **Breaking:** `rdoculous build` takes or refuses its output folder as `rdoc` does: it makes a missing folder, writes into a folder that holds RDoc's `created.rid`, and refuses any other, an empty folder included, with RDoc's reason. Each build writes `created.rid` at the site's root, so the next build, or a run of `rdoc`, writes into the folder, even after a build that Ctrl-C stopped. A site that an earlier RDoculous built has no `created.rid`, so the first build refuses it: delete the folder once, or name another with `--output`.
- A build writes the site's files into the output folder, each in place of the file of the same name, and leaves the folder's other files, as `rdoc` does. A file you add to the site, such as a `CNAME`, stays, where before the build refused the site. A folder that the site no longer has, such as a release's after you change `versions` or `oldest-version`, stays too, until you delete it.

### Removed

- RDoculous doesn't keep a record of the sites it built. You can delete the folder that held it: `~/.local/state/rdoculous` (or `$XDG_STATE_HOME/rdoculous`) on Linux and macOS, and `%APPDATA%\setdef\RDoculous\data` on Windows.

### Fixed

- A Markdown page that opens with YAML front matter, between two lines of `---`, shows it as GitHub shows it, as a table with a row for each key, and the page's title in the sidebar is its first heading. Before, the front matter showed as a rule and a heading, and the sidebar listed the page by the front matter's text, such as `status: accepted date: 2026-12-17`.
- A Ruby example's page shows its leading comment in the markup that a `:markup:` directive names, such as `# :markup: markdown`, in that comment or in the first comment of the file, where before it showed every leading comment as RDoc markup.
- With the default theme, the header of a page shows the whole project name at every window width from 320 pixels up, wrapping a long name onto up to three lines. Before, a name was cut short between 480 and 599 pixels, and at 1024 pixels and wider a long name ran under the search box. On a site with more than one version, the header shows the version once, in the version switcher, where it showed there and again after the name. The page's `<title>` still has the name and the version.

## [0.8.2] - 2026-12-17

### Fixed

- A build that reads RDoculous's record of the sites it built while another build writes it, or after a build stopped while writing it, reads the whole record, where before it could stop with a Ruby backtrace. A record that is cut short stops the build with a message that gives the record's path and says to delete it.

## [0.8.1] - 2026-12-17

### Added

- Choose your site's theme with the `theme` setting in `.config/rdoculous/config.kdl`. With `theme folio`, RDoculous sets each page as a sheet of a standards manual: a running head with the search, the versions, and a toggle between light and dark; the index in a left margin; and, on a class or module page, the class's ancestors in the order Ruby looks a method up, and each member's Ruby notation, such as `::new` or `#brew`, beside its signature and text. On folio's pages, one tint marks the version, page, and section you're reading, and nothing else. Without the setting, or with `theme aliki`, your site keeps the theme it has today. Every version of a site uses the one theme, and every page links your `style-sheet` after folio's style sheet, as after the default theme's. Your site has folio's style sheets, scripts, and fonts once, in a `theme/` folder beside the versions' folders, so with `root trunk` or `root latest`, a build stops when the docs at the root have a file or folder at `theme`. With folio, a class's comment that opens with a heading whose text is the class's name, such as `= Shop::Cart` or `= Cart`, shows without that heading, since the page's title is already the class's name.
- With `theme kumiko`, RDoculous sets each class or module page as a mosaic of hairline-ruled modules: the class's description beside its ancestors, constants, attributes, and every method's signature with the first sentence of its text, all on the first screen, then a row for each member, its signature beside its text, with its source a click away. You read a guide, a source page, or a folder's index in one module at a reading measure, between the index and "On this page", which sits closed under the title on a narrow window. Kumiko draws on a white or near-black ground in grays and one red, sets text in Zen Kaku Gothic New and code in Iosevka, colors code as folio does, and tells GitHub's five alerts apart by their form, from a dashed tip to a solid red caution. Your site has kumiko's files in `theme/`, as with folio. Every page links your `style-sheet` after kumiko's style sheet, and a class's comment that opens with a heading whose text is the class's name shows without that heading, as with folio.
- With `oldest-version` in `.config/rdoculous/config.kdl`, such as `oldest-version "1.0.0"`, RDoculous builds docs only for releases at or above that version. A release below it has no folder, and neither the version switcher nor the front page lists it. The value is a version as RubyGems writes it, and RDoculous orders versions as RubyGems does, so with `oldest-version "1.0.0"` RDoculous also leaves out the prereleases of 1.0.0, such as `v1.0.0.rc1`. RDoculous always builds trunk. `latest/` has the docs of the highest release at or above that version that isn't a prerelease, or trunk's docs when there is none. Without the setting, RDoculous builds every release. A value that RubyGems can't read as a version, such as `v1.0.0` or an empty string, stops the build with a message that gives its line.
- Choose which releases get docs with the `versions` setting in `.config/rdoculous/config.kdl`. With `versions major`, each major version has a folder, such as `v1/`, with the docs of its highest release. With `versions patch`, each release has a folder, such as `v1.2.3/`, and a release whose version has fewer than three numbers has a folder with three, so the docs of `v2` are in `v2.0.0/`. Without the setting, or with `versions minor`, each minor version has a folder, such as `v1.2/`, as before. A folder has its highest release's docs, a prerelease or not: with `versions patch`, `v1.3.0/` has 1.3.0.rc1's docs until you tag `v1.3.0`, and with `versions major`, `v2/` has 2.0.0.rc1's docs until you tag `v2.0.0`. A build after you change the setting puts every release's docs in other folders, so a link to a folder of the old setting, such as `v1.2/`, leads nowhere; a link to `latest/` keeps working.
- With `versions latest-and-trunk`, the site has trunk's docs and the latest release's, in `latest/`, and no folder for another release or a prerelease. Before your first release, `latest/` has trunk's docs, as without the setting. With `root latest`, the latest release's docs are at the site's root, and trunk's in `trunk/`.
- With `versions trunk`, the site has trunk's docs alone, in `trunk/` and again in `latest/`, and the front page lists trunk; with `root trunk`, trunk's docs are at the site's root. RDoculous stops a build with `versions trunk` and `root latest`, with a message that gives the line of `root`, since the site has no release to put at its root.
- With `versions latest`, the site has the latest release's docs alone, in `latest/`, and the front page lists that release; with `root latest`, its docs are at the site's root. Before your first release, the site has trunk's docs, where `root` puts them and again in `latest/`. RDoculous stops a build with `versions latest` and `root trunk`, with a message that gives the line of `root`, since the site leaves trunk out once you tag a release.

## [0.8.0] - 2026-12-16

### Added

- A prerelease, such as `v1.3.0.rc1` or `v1.3.0-beta.1`, gets docs: the folder of its minor version, such as `v1.3/`, has the docs of the minor version's highest release, a prerelease or not, so a minor version with only prereleases has its highest prerelease's docs until you tag its release. `latest/` keeps the docs of the highest release that isn't a prerelease, as `gem install` without `--prerelease` chooses a version. With `v1.5.0` and `v1.5.1.rc1`, `v1.5/` has 1.5.1.rc1's docs, and 1.5.0's docs are in `latest/`, where the version switcher and the front page link to them.
- `rdoculous build --config <file>` builds with the settings in that file in place of your project's `.config/rdoculous/config.kdl`, so one repository can keep the settings for another's docs.
- Each release has an app for Windows on x64, `rdoculous-x64-mingw-ucrt.zip`, and on ARM64, `rdoculous-aarch64-mingw-ucrt.zip`.
- `rdoculous build` builds a project that git can't read, when git isn't on PATH or no git repository holds the folder it runs in, as RDoc builds one. It reads the folder's files as they are, uncommitted changes included, and builds the files RDoc would read there: what each folder's `.document` lists, or else every file RDoc can parse, leaving out hidden files, `test/` and `spec/`, and what the `exclude` of `.rdoc_options` covers. Your settings file's sections, `exclude`, and `main-page` apply as in a git repository. The site has trunk's docs and no releases, and RDoculous says on standard error which folder it reads and why. Before, the build stopped: without git it printed a Ruby backtrace, and outside a repository it said `git rev-parse` failed.

### Changed

- RDoculous keeps its record of the sites it built in its state folder, `~/.local/state/rdoculous` (or `$XDG_STATE_HOME/rdoculous`) on Linux and macOS and `%APPDATA%\setdef\RDoculous\data` on Windows, instead of a `.rdoculous-site` file in each site.
- A build refuses an output folder whose site someone changed or added a file to, such as a `CNAME`, and a site built for another user or on another computer. Delete such a folder, or name another with `--output`.
- **Breaking:** The app for ARM64 Linux, `rdoculous-aarch64-linux.tar.gz`, runs on Linux with glibc 2.39 or newer, such as Debian 13, Ubuntu 24.04, and AlmaLinux 10, where it ran on glibc 2.28 or newer. It doesn't start on Debian 12, Ubuntu 22.04, AlmaLinux 9, or older systems. The app for x86-64 Linux, `rdoculous-x86_64-linux.tar.gz`, still runs on glibc 2.28 or newer.

### Fixed

- The warning about an `:include:` of a file that isn't there gives the path of the page that includes it in your project, such as `doc/guide.rdoc`, where it gave a path in a temporary folder that you couldn't find.
- A link inside a `<noscript>` in raw HTML in a Ruby comment is checked by `check-links`, and the file it leads to reaches the site, as they did before 0.5.0.
- A file that only a `longdesc` or `cite` attribute in a page's raw HTML names, such as the text an image's `longdesc` leads to, reaches the site, where before the site had a broken link to it.
- A build stops with a one-line message, not a backtrace, when raw HTML in a Markdown page or a Ruby comment has an element such as `<script>` after an open `<frameset>`, which a browser could read in more than one way. The message gives the version and, for a Markdown page, the file's path, such as `trunk: README.md has HTML that a browser could read in more than one way, so RDoculous can't read it`. For a Ruby comment it gives the page the comment is on, such as `A.html`.
- A Ruby example's page shows the text of a file given in an `:include:` in the example's leading comment, as other pages do, when the file is among the version's files, where before RDoculous left the directive out. A build stops, as for any page, when the file is outside the version.

## [0.7.3] - 2026-12-16

### Changed

- RDoculous leaves `created.rid`, RDoc's record of when it wrote a folder, out of each version's folder of a site.
- A release is a tag of `v` followed by a version as RubyGems writes one, such as `v1.2.3.4` or `v2`, and RDoculous orders releases as RubyGems orders versions. Before, a release was a tag of three numbers, such as `v1.2.3`, so RDoculous left a tag such as `v1.2.3.4` out of the site. The docs of a release whose version has one segment, such as `v2`, are in `v2.0/`. Of two tags of equal versions, such as `v1.0` and `v1.0.0`, RDoculous builds the one whose tag sorts last, byte by byte, `v1.0.0`.

### Fixed

- On a Markdown page, a URL in a tag of raw HTML that starts with a slash leads from the root of the version's files in a `longdesc` or a `cite` too, as it does in an `href`, a `src`, and a `srcset`. Before, it led from the root of the server, so the page's `<img longdesc="/docs/chart.txt">` or `<q cite="/docs/source.html">` led to a file that isn't there.
- On the main page, `index.html`, the sidebar marks the main page's file as the page being read, as it does on the file's own page, such as `README_md.html`: its link is the current page, and the folders that hold it are open. Before, the link was unmarked and those folders were closed.

## [0.7.2] - 2026-12-14

### Added

- The app holds the source of the Rust crates under MPL-2.0 that its gems compile in, the files crates.io serves, in `app/build/sources/`, which `app/LICENSE-crates.txt` lists with each file's SHA-256.
- The app's `app/LICENSE-crates.txt` holds the Unicode License v3 for the crates caseless, regex-syntax, unicode-normalization, and unicode-width, which compile in tables built from Unicode's data files, and the MIT License of the base16 themes that the crate syntect packs into its data.

### Changed

- The app holds the license texts and notices of the Rust crates that its gems compile into their extensions at `app/LICENSE-crates.txt`. Before, it held them at `app/NOTICES.txt`.
- In the sidebar, a folder's name isn't a link to the folder's index: a reader opens or closes the folder's list by clicking its name, as with a group's title. RDoculous writes each folder's index at the same path as before, such as `docs/contributors/index.html`, so a link to it from another page or site keeps working.

## [0.7.1] - 2026-12-14

### Added

- Put the latest version's docs at your site's root with `root latest` in `.config/rdoculous/config.kdl`. Each page that would be in `latest/`, such as `latest/docs/how-to/install-with-mise_md.html`, is at the root instead, such as `docs/how-to/install-with-mise_md.html`, and the site has no `latest/` folder and no front page. `trunk/` and each release's folder, such as `v1.0/`, stay where they are, and before your project's first release, the root holds trunk's docs. A build with `root latest` stops when the latest version's docs have a file or folder at `trunk`, `libraries`, or a release's folder, where the site puts its own.
- The app's `app/NOTICES.txt` holds the license texts and notices of the Rust crates that its gems compile into their extensions, and the URL of each crate's source on crates.io.

### Fixed

- RDoculous lists the main page's file, such as `README.md`, in the sidebar's section that holds it, by its first heading, linked to the page at the file's path, such as `README_md.html`, as it lists any other page. It lists that page in the index of the folder that holds the file too, such as `profile/index.html` with `main-page "profile/README.md"`. Before, it listed the page in neither.
- A build with `root trunk` stops when trunk's docs have a file or folder at a release's folder, such as an image at `v1.0/logo.png`, where RDoculous puts that release's docs. Before, the build mixed trunk's file into the release's docs.

## [0.7.0] - 2026-12-14

### Added

- List a section of the sidebar as a tree of its folders and files, as an editor shows a project, with `mode="files"`, such as `section "Examples" path="demos/**" mode="files"`. The section shows each folder and page by its name as written, such as `app_todo` and `README.md`, and each group as a folder by its title. A folder or page that a path `call` matches shows the call's text, as in any section, and RDoculous applies a `(regex)` `call` to the folder's or page's name and doesn't humanize the result. Every page keeps its path. Without `mode`, or with `mode="pages"`, a section lists each folder by its name humanized and each page by its first heading. On a page that a section with `mode="files"` lists, that section is open and every other section of the sidebar that links to other pages is closed, the list of classes and modules included, so the sidebar shows the files around the page.
- Put trunk's docs at your site's root with `root trunk` in `.config/rdoculous/config.kdl`. Each page that would be in `trunk/`, such as `trunk/docs/how-to/install-with-mise_md.html`, is at the root instead, such as `docs/how-to/install-with-mise_md.html`, and the site has no `trunk/` folder and no front page. `latest/` and each release's folder, such as `v1.0/`, stay where they are. A build with `root trunk` stops when trunk's docs have a file or folder at `latest` or `libraries`, where the site puts its own. Without `root`, or with `root index`, the site's root holds the front page, the list of versions.

### Changed

- **Breaking:** In the sidebar, RDoculous splits a folder's name into words at each `-`, as it does at each `_`, so `docs/how-to` shows as How To, not How-to, and a section of `docs/how-to/**` without a title is titled How To. It keeps every word of the name, so `docs/order_id` shows as Order Id, not Order. To keep the hyphen, give the folder its anchor text with a `call`, such as `call "docs/how-to" "How-to"`.
- **Breaking:** In a section without `mode="files"`, the sidebar lists the page of a source file whose type is in `with-files` by the file's name without its extension, humanized as a folder's name is, so `test/cart_test.rb` shows as Cart Test, not `cart_test.rb`, whatever classes the file defines. RDoculous shows such a page by the text of a path `call` that matches it, as it shows any page, and applies a `(regex)` `call` to the file's name before it humanizes the name, so with `call (regex)#"_test$"# ""`, `test/cart_test.rb` shows as Cart. A section with `mode="files"` lists the page by the file's name, such as `cart_test.rb`.
- **Breaking:** A `group`'s pattern is a path from its section's folder, the whole folder names in the section's pattern before its first wildcard, rather than from the repository's root. In `section "Examples" path="examples/**"`, `group "Apps" path="app_*"` lists the pages of `examples/app_*`, and in `section path="docs/{how-to,reference}/**"`, `group "Payments" path="*/pay*"` lists `docs/how-to/pay-with-a-card.md` and `docs/reference/payments.md`. A group written with a path from the root, such as `group "Apps" path="examples/app_*"` in that Examples section, matches none of the section's pages until you take the section's folder out of its pattern. In a section without `path`, a group's pattern is a path from the repository's root.
- **Breaking:** RDoculous reads the pattern of a path `call` inside a `section` or a `group` as a path from the section's folder, the whole folder names in the section's pattern before its first wildcard, as it reads a `group`'s pattern, rather than from the repository's root. In `section "Examples" path="examples/**"`, with `call "app_all_events" "All Events App"` in the section or in one of its groups, such as `group "Apps" path="app_*"`, RDoculous shows the folder `examples/app_all_events` as All Events App. A call written with a path from the root, such as `call "examples/app_all_events" "All Events App"` in that section, matches nothing until you take the section's folder out of its pattern. RDoculous still reads the pattern of a call at the top of the file, or in a section without `path`, as a path from the repository's root, and applies a `(regex)` call, which matches anchor text rather than paths, as before.
- **Breaking:** The `examples` setting is gone, and so is the Examples section of the sidebar, which listed each example by its README's first heading. A settings file with `examples` fails its check, which gives the setting's line. List your examples in a section like any other, such as:


  The section lists `examples/` as a tree of its folders and files, each by its name, with the examples that each `group` covers in a folder by the group's title. To drop words such as "Example" from the sidebar's links, as RDoculous did for `trim-titles`, give a section without `mode="files"` a `(regex)` `call`, such as `call (regex)#"\s+Example$"# ""`; RDoculous removes each match of its expression from the anchor text it takes from each page's first heading.
- **Breaking:** `examples/` is a folder like any other outside `doc/` and `docs/`. An example's Markdown or RDoc file, such as `examples/cart/README.md`, gets a page only when a section's `path` covers it, and an example's Ruby file, such as `examples/cart/app.rb`, only when the section that lists it also has `rb` in its `with-files`, as any other source file does, such as `section "Examples" path="examples/**" with-files="rb"`. Without such a section, the examples' files have no pages, and a link to one leads to a copy of the file.
- **Breaking:** RDoculous reads every signature in `sig/` into the reference, whatever folder of `sig/` it is in, so a class that a signature in `sig/examples/` declares, such as `CartApp` in `sig/examples/cart/app.rbs`, has a page in Classes and Modules, as `Shop::Cart` in `sig/shop/cart.rbs` does. To keep a folder's signatures out of the reference, leave them out of the site with `exclude`, such as `exclude "sig/examples/**"`.
- **Breaking:** The site's search finds only the reference, the classes, modules, constants, and methods of `lib/` and `sig/`, as the search of a site that RDoc builds alone does. It no longer finds a guide by its title or an example by its path; the sidebar lists those pages. The `hide` setting no longer takes `searchable`, and a settings file with it fails its check, which gives the setting's line.
- A Ruby file in `lib/` or a signature in `sig/` gets a page that shows its source when its type is in the `with-files` of the section that lists it, as any file of that type does, and the section lists the page. With `section "Source" path="lib/**" with-files="rb"`, `lib/shop/cart.rb` has the page `lib/shop/cart_rb.html` in the Source section, and `Shop::Cart` keeps its page, `Shop/Cart.html`, in Classes and Modules.
- On a class's or module's page, the sections of the sidebar that list the guides are open, as on every page outside a section with `mode="files"`.
- **Breaking:** A link to a Ruby file in `lib/` or a signature in `sig/`, such as `lib/shop/cart.rb`, leads to the file's page when the section that lists the file has its type in `with-files`, and to a copy of the file otherwise, as a link to an image does, rather than to the page of the class whose name matches its path, such as `Shop/Cart.html`. To lead a reader to the class's page, link the page by its path from yours, such as `../Shop/Cart.html` from `doc/guide.md`.
- A project's examples, in a section whose `path` covers them, are pages of their version like any other, each at the path it had, such as `examples/cart/app_rb.html`, with the sidebar and the search that every page of the version has, in place of a separate viewer with a sidebar, a search, and a "Back to the docs" link of its own. The sidebar lists the examples' pages by folder, as it lists the guides. A class's name in an example's comment links to the class's page. `examples/index.html` is the index of the `examples/` folder, as for any folder of pages, and the page of `examples/README.md` stays at `examples/README_md.html`.

### Fixed

- RDoculous builds a page of each RDoc file at the root of a version, such as `CONTRIBUTING.rdoc`, as it does of each Markdown file there. Before, it built a page of the README alone among the root's RDoc files.
- RDoculous builds a page of every Markdown or RDoc file that a section's `path` covers, wherever the file is in the version, and lists the page in the section. With `section "Formal Proofs" path="proofs/**"`, `proofs/README.md` and `proofs/induction/lemma-1.md` have pages, listed in the Formal Proofs section. It does the same for a `group`'s `path` in a section without `path`, so with `section "Learn More" { group "Proofs" path="proofs/**" }`, `proofs/README.md` has a page, listed in the Proofs group of Learn More. Before, RDoculous built pages only of the Markdown files at the root and in `doc/`, `docs/`, and `examples/`, and of the RDoc files in `doc/` and `docs/`, whatever the sections said.
- A link to a Ruby file outside `lib/` that has no page, such as `test/cart_test.rb` without a section whose `with-files` has `rb`, leads to a copy of the file, as a link to an image does. Before, it led to a page that the build didn't write, so the link check failed the build.
- A link to a Markdown or RDoc file that RDoculous doesn't read, such as `test/README.md`, leads to a copy of the file. Before, it led to a page that the build didn't write, such as `test/README_md.html`, so the link check failed the build. A link to a Markdown file that the version doesn't have now fails the check by the path written, such as `doc/gide.md`.
- A link to a file of a type in a section's `with-files`, such as `demos/app_todo/app.js` with `section "Examples" path="demos/**" with-files="rb,js"`, leads to the file's page, as a link to a Ruby file there does. Before, it led to a copy of the file.

## [0.6.0] - 2026-12-13

### Added

- Give the site's front page, the list of versions at the site's root, your website's header, navigation, and footer with the `version-index` setting, the path of an ERB template in your project, such as `version-index "docs/.front-page.html.erb"`. RDoculous reads the template from the commit that HEAD points to, renders it with Ruby's ERB in its `-` trim mode, and runs its Ruby without loading any other file or gem of your project. The template has three locals:
  - `name`, the project's name;
  - `style_sheets`, the path from the site's root of each style sheet that the latest version's pages link, such as `v1.2/css/rdoc.css`, in their order;
  - `versions`, each version as the version switcher lists them, trunk first and then each release, newest first. Each has `name`, such as `trunk` or `v1.2.3`, without the " (latest)" that the switcher adds; `href`, such as `v1.2/index.html`; `folder`, such as `v1.2`; `latest`, true for the one version whose docs `latest/` holds; `semver`, the release's version as SemVer 2.0.0 writes it, or `nil` for trunk and for a tag whose text after `v` isn't a SemVer version; and `gem_version`, the release's version as RubyGems writes it, or `nil` for trunk.

  ERB doesn't escape what `<%=` writes, so write `ERB::Util.h(version.name)` for text in HTML. A build stops with the template's path and line when the template raises an error.
- Give a section's source files pages, and list them in the section, with `with-files`, the types of the files by their extensions, such as `section "Examples" path="demos/**" with-files="rb,js"`. Each file of those types that the section lists, such as `demos/widgets/barchart.rb` or `demos/app_todo/app.js`, gets a page with the file's name as its title and its source below, and the section lists the page by folder, beside its Markdown and RDoc pages. A Ruby file's page shows its leading comment before its source. A Ruby file in `lib/` and a signature in `sig/` keep their classes' pages, and a Markdown or RDoc file stays a page, whatever types you give.

### Changed

- **Breaking:** A build checks links by default. When a link in your pages or comments, in any version, leads nowhere, the build fails and leaves the output folder as it was. To build such a site, fix the link, add what it leads to, or turn the check off with `check-links #false` in `.config/rdoculous/config.kdl`.

## [0.5.4] - 2026-12-13

### Changed

- The apps for Linux, `rdoculous-x86_64-linux.tar.gz` and `rdoculous-aarch64-linux.tar.gz`, run on Linux with glibc 2.28 or newer, such as Debian 10 and AlmaLinux 8. Before, they needed glibc 2.39 or newer.

## [0.5.3] - 2026-12-13

### Added

- Each version's docs, and its examples viewer, have an `aliki-license.txt` beside the `css/` and `js/` folders of Aliki, RDoc's theme. It holds the MIT license that Aliki's files come under, which asks that its notice accompany them.

## [0.5.2] - 2026-12-13

### Added

- Gather some of a section's pages into a folder of the docs' sidebar with the `group` setting, inside a `section`. A group has an optional title and a pattern of paths, as `section` has, such as `group "Applications" path="demos/app_*"`, and lists the section's pages that the pattern covers, by folder. RDoculous shows a section's groups in the order you write them, before the section's other pages and folders, and lists each page in the first group whose pattern covers it. It titles a group that has no title from its pattern, as it titles a section, so `demos/widgets/**` gives Widgets. A `call` inside a `group` applies within that group. A group's title in the sidebar isn't a link.

## [0.5.1] - 2026-12-13

### Changed

- A site of a project with no release has a `latest/` folder, a copy of `trunk/`, so a link to `latest/` works from the project's first build. The front page shows trunk as `trunk (latest)`. Once the project has a release, `latest/` is a copy of the folder of the release with the highest version number.

## [0.5.0] - 2026-12-13

### Added

- A Markdown file's math and Mermaid diagrams are drawn in the reader's browser, as on GitHub.com: `$x^2$`, `$$` blocks, and fenced `math` blocks by MathJax, and fenced `mermaid` blocks by Mermaid, in the page's light or dark theme. The site holds the scripts, with their licenses, in a `libraries/` folder beside the versions, so a page loads nothing from another server, and a site is about 6 MB larger. A diagram is drawn only when a web server serves the site, not when a browser opens it from files, and a diagram that asks for the ELK layout stays as its source.

### Removed

- **Breaking:** Releases have no app for Linux with musl, such as Alpine, so there is no `rdoculous-x86_64-linux-musl.tar.gz` or `rdoculous-aarch64-linux-musl.tar.gz`. Earlier releases keep theirs.

### Fixed

- RDoculous reads a Ruby example's leading comment as Ruby reads the file, and leaves out a line of a heredoc that starts with `#`, which Ruby reads as part of a string. Before, the example's page could show such a line as its comment.
- An image in a Markdown page that is wider than the page's column shrinks to the column, as on GitHub.com. Before, it ran past the column and made the page scroll sideways.
- A Markdown file that isn't valid UTF-8 gets a page, which shows the bytes that aren't UTF-8 as replacement characters (�). Before, the build left the file out, either without a message or with a warning from RDoc that gave the path of a temporary copy, and a link to its page led nowhere.
- RDoculous reads the text inside a raw `<textarea>` or `<title>` as text, as a browser does. Before, `check-links` failed a build on a link written as text there that led nowhere, and RDoculous copied into the site the file such a link named.

## [0.4.1] - 2026-12-13

### Added

- A site of a project with a release has a `latest/` folder, a copy of the docs of the release with the highest version number, whatever order the tags were made in, so a link to `latest/` from a project's website or README keeps leading to the docs of the highest release as releases come out. A page in `latest/` shows that release as its version in the switcher. The switcher and the front page don't list `latest/` as a version of its own.
- Divide the docs' sidebar into sections with the `section` setting. A section has an optional title and a pattern of paths, as `exclude` takes, such as `section "For Contributors" path="docs/contributors/**"`, and lists the pages the pattern covers, by folder, without the whole folder names before the pattern's first wildcard, so `section "Ready Reference" path="docs/{how-to,reference}/**"` shows How-to and Reference inside it. RDoculous shows the sections in the order you write them, in the Pages section's place, and lists each page in the first section whose pattern covers it. It titles a section that has no title from its pattern, so `docs/contributors/**` gives Contributors. A section without `path` lists every page that no other section lists; when every section has a path, a Pages section after them lists those pages. The examples viewer's sidebar still lists every example.
- Set the anchor text of a folder or page in the docs' sidebar with the `call` setting. With a path pattern, as `exclude` takes, `call "docs/reference" "Detailed Info"` gives the folder or page whose own path the pattern matches the anchor text Detailed Info, as written, and the first such call in the file wins. With a regular expression, written as a raw string after `(regex)`, `call (regex)#"^verif(y|ies)_"# ""` replaces each match in the anchor text RDoculous would give: in a folder's name, before RDoculous humanizes it, and in the text of a page's first heading. Every such call applies, in the order you write them, and `\1` in the second string stands for the first capture. A `call` inside a `section` applies within that section, and one at the top of the file applies to the whole sidebar. The examples viewer's sidebar and the Examples section don't take calls.

### Changed

- The sidebar's Pages section no longer has the id `fileindex-section`, which Aliki's template gave it, so a style sheet or script that selects `#fileindex-section` matches nothing. Each section of the sidebar, the Pages section included, is a `div` with the class `nav-section`.

### Fixed

- Ctrl-C or SIGTERM at any point of `rdoculous build` leaves either the old site or the new one in the output folder, whole. Before, a signal that arrived while the build deleted the old site, or just after, could leave the output folder missing or partly deleted.
- When you write a group pattern twice in the `examples` setting, as in `group "app_*"` given twice, the Examples section lists the group once, not once for each time.

## [0.4.0] - 2026-12-13

### Changed

- **Breaking:** The `examples` setting no longer takes a `hide` child node. Use the `hide` setting with a path from the repository's root, such as `hide "examples/verify_*"` in place of `examples { hide "verify_*" }`.
- **Breaking:** The `hide` setting leaves the pages its patterns cover out of the site's search too, as well as out of the sidebar: the search of the docs and the search of the examples viewer. To keep such pages in the search, give the setting `searchable=#true`, as in `hide "docs/faq.md" searchable=#true`.
- The sidebar shows each folder by its name humanized, with the first letter of each word capitalized, so `docs/for_contributors` shows as For Contributors, and `docs/how-to` as How-to. This holds for the Pages section and for the examples viewer's sidebar.
- A build reads each version's list of files from git once, where it read the list three times, so a build of a project with many versions makes fewer calls to git.
- The `check-links` setting checks the links in your pages as RDoculous renders them, so a build that checks links takes less time. It no longer checks the links that RDoculous and RDoc write themselves, such as those of the sidebar, the version switcher, and a folder's index, or a link to an id that only the theme's templates give, such as the search field's.

## [0.3.1] - 2026-12-13

### Added

- The `exclude` setting leaves files out of the site. It takes one or more patterns of paths from the repository's root, such as `exclude "AGENTS.md" "docs/drafts/**"`, and RDoculous doesn't build a page of a file that a pattern covers or copy such a file into the site, even when a page links to it. A pattern matches as Ruby's `File.fnmatch?` matches with `File::FNM_PATHNAME` and `File::FNM_EXTGLOB`, and covers a file when it matches the file's path or the path of a folder the file is in, so `docs/drafts` and `docs/drafts/**` both cover every file below `docs/drafts/`.
- A fenced code block with a language in a Markdown file, such as ` ```ruby ` or ` ```json `, shows highlighted on its page, as it does on GitHub.com. A block of Ruby has the colors RDoc gives Ruby in a comment. The first word of the info string names the language, in any case.
- The `hide` setting leaves pages out of the sidebar. It takes one or more patterns, as `exclude` does, such as `hide "CONTRIBUTING.md" "docs/archived/**"`. RDoculous still builds each page that a pattern covers, so a link to it and its URL still work, and leaves it out of the Pages section, the examples viewer's sidebar, and the Examples section, which leaves out an example whose `README.md` a pattern covers.

### Fixed

- A `style-sheet` file comes from the commit that `HEAD` points to, as the other files of trunk do, so an edit of it that you haven't committed no longer reaches the site. The file must be a plain file in that commit.

## [0.3.0] - 2026-12-13

### Changed

- **Breaking:** The docs of trunk come from the commit that `HEAD` names, as each release's come from its tag, and no longer from the files in your checkout. A file that git doesn't track, such as a draft in `doc/`, and a change you haven't committed no longer reach the site, so commit a change before you build to see it. The settings file and a `style-sheet` file are still read from the checkout, and a `style-sheet` file must be one that `HEAD` holds.

### Fixed

- The examples viewer's sidebar no longer shows an empty Classes and Modules section.

## [0.2.0] - 2026-12-12

### Added

- The `examples` setting says how the docs' Examples section lists the examples. Each `group` takes a pattern, such as `group "app_*"`, that matches an example's path from `examples/` as Ruby's `File.fnmatch?` matches with `File::FNM_PATHNAME` and `File::FNM_EXTGLOB`. The section lists the groups in the order they have in the file, each titled from its pattern's text before the first wildcard, such as Apps, and lists an example that no group matches after them. Each `hide` takes a pattern too, and leaves the examples it matches out of the section while the viewer keeps their pages. With `examples trim-titles=#false`, the section lists each example by its README's first heading as written.
- A project can publish its docs site to GitHub Pages by calling `setdef/RDoculous/.github/workflows/github-pages.yml` from a workflow in its repository, pinned to a release of RDoculous by tag or by commit. The workflow builds the site with that release, from the project's default branch and its release tags, and deploys it to the project's Pages. `docs/how-to/publish-to-github-pages.md` shows the calling workflow and the settings to change.

### Changed

- **Breaking:** Each Markdown file (`.md`) of a version renders as GitHub.com renders a repository's Markdown, with GitHub Flavored Markdown and the features GitHub documents: alerts such as `> [!WARNING]`, footnotes, task lists, emoji shortcodes such as `:tada:`, math written with `$`, and the raw HTML GitHub keeps, such as `<details open>`, `<summary>`, `<picture>`, and `<kbd>`. HTML that GitHub removes, such as `<script>`, an `<iframe>`, a `style`, a handler such as `onclick`, or a `class`, is removed from the page. A class or method name in a Markdown file is plain text, as on GitHub.com, not a link to the reference. Math and Mermaid diagrams show as their source.
- **Breaking:** A heading on a Markdown page has the id GitHub.com gives it: `user-content-` and its text in lowercase, with spaces as hyphens and other punctuation left out, and `-1`, `-2` after a repeated heading's id. The prefix keeps a heading such as `## Table of contents` from sharing an id with an element of the page's theme. A link to a heading, such as `guide.md#getting-started` from another file or `#install` on the same page, reaches that heading. The `id` and `name` of a tag in a page's raw HTML, such as `<a name="install"></a>`, get the same prefix, and a link such as `#install` reaches them. A page that opens at `#install`, as a URL copied from GitHub.com names the heading, scrolls to the heading. The `label-` anchors that RDoc gave each heading of a Markdown page are gone.
- **Breaking:** Comments in `.rb` and `.rbs` files, and `.rdoc` files, render as RDoc renders them, in whichever markup RDoc gives each, so a project's comments read on the site as they do with RDoc. In a comment written in Markdown, RDoc's Markdown escapes `<details>` and other tags that GitHub keeps, an image's alt text ends at its first space, and a heading's id leaves out underscores, as `max_retries` becomes `maxretries`.
- A Markdown page's title in the sidebar, its folder's index, the search, and the Examples section is the text of its first heading, without its formatting.
- A version's examples have a separate viewer in the `examples/` folder of the version's docs: a page of each Ruby and Markdown file in `examples/`, at the path its page had before, with a sidebar of the examples' files, a search of the examples alone, and a link back to the docs. The viewer's main page is `examples/README.md`, or else an index of the examples' folders.
- The docs' pages and search leave the examples out, and the docs' sidebar has an Examples section instead. It lists each example, a folder under `examples/` that holds a `README.md`, by its README's first heading, linked to the README's page in the viewer. In a tree of folders, such as `examples/apps/todo/`, the folder that holds an example is its group, titled from the folder's name, such as Apps, and the section leaves out a word at either end of an example's title that repeats its group's title or "Examples", so "Login Form Example" lists as "Login Form".

### Fixed

- The warning that RDoc prints about a directive in an example's comment, such as a `:call-seq:` with no blank line after it, names the example by its path in the project, such as `examples/cart/app.rb`, in place of its path from the examples viewer's root.
- The Examples section keeps the spaces inside an example's title as its README's heading writes them, in place of one space between each two words.
- A URL in a Markdown page's raw HTML that starts with one `/`, such as `<img src="/docs/logo.png">` or `<a href="/LICENSE">`, leads from the root of the version's files, as on GitHub.com and as a Markdown link or image does, and the site holds the file it leads to.
- The line that says RDoculous left out a file RDoc can't parse, such as an RBS signature, no longer names the file `a.rbs` in RBS's message. It gives the file's path once, followed by RBS's line, column, and reason.

## [0.1.9] - 2026-12-12

### Fixed

- A site with only one version no longer shows a version switcher on its pages, because there is nothing to choose.

## [0.1.8] - 2026-12-12

### Added

- Each release has an app for Linux with musl, such as Alpine, on x86_64 and arm64: `rdoculous-x86_64-linux-musl.tar.gz` and `rdoculous-aarch64-linux-musl.tar.gz`. It needs nothing installed but musl and git.

## [0.1.7] - 2026-12-12

### Added

- The `main-page` setting gives the path of a file in the project, such as `profile/README.md`, that is the main page of each version in place of the README at the root of its repository. The file is the version's `index.html` and also has its page at its own path, and a version without a file at that path takes the README at its root. A link in a project's Markdown to the file reaches the main page, and the relative links of the file lead from the folder it is in.

## [0.1.6] - 2026-12-12

### Fixed

- The site's front page, `index.html`, has the style of the site's other pages: it links Aliki's style sheet, RDoculous's, and a project's `style-sheet`, from the folder of the latest release, or of `trunk/` when there is no release. Its `<body>` has the class `rdoculous-front-page`, so a project's style sheet can single the page out with a selector such as `body.rdoculous-front-page`.

## [0.1.5] - 2026-12-12

### Added

- The `style-sheet` setting gives the path of a CSS file in the project, such as `doc/custom.css`. Every page of every version links it after RDoculous's style sheet, and the file is in each version's docs at its file name. A build stops, printing the setting's line, when git lists no such file in the project.

## [0.1.4] - 2026-12-12

### Added

- The site's search finds each guide in `doc/` and `docs/` by its title, as it finds each example by its path, and shows it with the type `guide`.

### Fixed

- The sidebar lists a page whose first heading holds a link, such as `# Using [RDoc](https://ruby.github.io/rdoc/)`, by the heading's text with its formatting and without the link, so a link no longer sits inside the link to the page.

## [0.1.3] - 2026-12-12

### Added

- A file that a tag in a Markdown HTML block shows or links to, such as the image in `<p align="center"><img src="images/logo.png"></p>`, is in the site at the path the tag gives, as a file that a Markdown image or link names is.

## [0.1.2] - 2026-12-12

### Changed

- Ctrl-C during `rdoculous build` stops the build, prints `rdoculous: build stopped` on standard error instead of Ruby's backtrace, leaves the output folder as it was, and exits with 130.
- RDoc's warnings reach the terminal as RDoc prints them, as they did before 0.1.1: an `rdoc-ref:` that leads nowhere goes to standard output, and a warning names its file by the path RDoc gives it, in a temporary folder, with no version in front.

## [0.1.1] - 2026-12-12

### Added

- `doc/` and `docs/`, and each folder in them, have an index page, `index.html`, as `examples/` and its folders do. It links to each page in the folder and to the index page of each folder in it.
- The name of each folder in the sidebar links to the folder's index page.

### Changed

- RDoc's warnings, such as for an `:include:` of a file that isn't there or an `rdoc-ref:` that leads nowhere, go to standard error, not standard output, one line each that starts with the version, and name a file by its path in the project, not in a temporary folder.

## [0.1.0] - 2026-12-12

### Added

- `rdoculous build`, which builds the docs site of the Ruby project in the current git repository into `tmp/site`, or the folder given with `--output`: `trunk/` from the checkout, one `vMAJOR.MINOR/` for each released minor version from its newest patch tag, and an `index.html` that links to each.
- `rdoculous --help` and `rdoculous --version`.
- Every page's title holds the project's name and the page's version.
- A project's settings file, `.config/rdoculous/config.kdl`, read from the checkout for every version. Each release comes with its KDL Schema, `rdoculous.schema.kdl`, and a build stops, printing the line of each fault, when the file doesn't match it.
- The `name` setting gives the project's name for every page's title and the site's index, in place of the name of the repository's folder.
- The `check-links` setting makes a build fail, printing each page and link, when a link between the site's pages, or to a heading on one, leads nowhere; the output folder stays as it was.
- A link in a project's Markdown to its README reaches the site's main page.
- A link in a project's Markdown to a Ruby file in `lib/` or an RBS file in `sig/` reaches the reference page of the class or module whose name matches the file's path, such as `Shop/Cart.html` for `lib/shop/cart.rb`, or else of the module whose name matches its folder.
- A Markdown image keeps its whole alt text, as plain text, and none of it shows as text after the image.
- Markdown inside a `<details>` block, or inside another HTML block, renders as GitHub renders it, and a heading's anchor keeps its underscores.
- A version switcher on every page lists trunk and every released version, marks the latest release, and shows the version the page is part of; the site's `index.html` marks the latest release too.
- The sidebar lists a project's pages by their first heading, nested in the folders that hold them.
- Each Ruby and Markdown file in `examples/` has a page. A Ruby example's page shows its leading comment, then its source, and its classes stay out of the reference, as do those of the signatures in `sig/examples/`. The sidebar lists the examples by folder, and the search finds each by its path.
- A build stops, and prints the page and the path, when the path in an `:include:` directive leads out of the version's files, so a build never publishes another file of the computer that builds it.
- Each Markdown file at a project's root, such as `CHANGELOG.md`, has a page, such as `CHANGELOG_md.html`, and the main page is also at the path of its file's page, such as `README_md.html`.
- `examples/` and each folder in it have an index page, `index.html`, which links to each page in the folder and to the index page of each folder in it.
- A file of the version that a page shows or links to, such as an image in `docs/images/` or a `LICENSE.txt`, is in the site at the path the page gives, so the image shows and the link works as on GitHub. A path that starts with a slash, such as `/doc/images/chart.png`, leads from the root of the version's files, as GitHub leads it from the root of the repository.
- A file that RDoc can't parse, such as an RBS signature that RBS can't read, no longer stops the build. RDoculous leaves the file out of that version's docs, prints the version, the file's path and why on standard error, and builds the rest.

[Unreleased]: https://github.com/setdef/RDoculous/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/setdef/RDoculous/releases/tag/v1.0.0
[0.18.0]: https://github.com/setdef/RDoculous/releases/tag/v0.18.0
[0.17.4]: https://github.com/setdef/RDoculous/releases/tag/v0.17.4
[0.17.3]: https://github.com/setdef/RDoculous/releases/tag/v0.17.3
[0.17.2]: https://github.com/setdef/RDoculous/releases/tag/v0.17.2
[0.17.1]: https://github.com/setdef/RDoculous/releases/tag/v0.17.1
[0.17.0]: https://github.com/setdef/RDoculous/releases/tag/v0.17.0
[0.16.1]: https://github.com/setdef/RDoculous/releases/tag/v0.16.1
[0.16.0]: https://github.com/setdef/RDoculous/releases/tag/v0.16.0
[0.15.2]: https://github.com/setdef/RDoculous/releases/tag/v0.15.2
[0.15.1]: https://github.com/setdef/RDoculous/releases/tag/v0.15.1
[0.15.0]: https://github.com/setdef/RDoculous/releases/tag/v0.15.0
[0.14.1]: https://github.com/setdef/RDoculous/releases/tag/v0.14.1
[0.14.0]: https://github.com/setdef/RDoculous/releases/tag/v0.14.0
[0.13.0]: https://github.com/setdef/RDoculous/releases/tag/v0.13.0
[0.12.4]: https://github.com/setdef/RDoculous/releases/tag/v0.12.4
[0.12.3]: https://github.com/setdef/RDoculous/releases/tag/v0.12.3
[0.11.2]: https://github.com/setdef/RDoculous/releases/tag/v0.11.2
[0.12.2]: https://github.com/setdef/RDoculous/releases/tag/v0.12.2
[0.12.1]: https://github.com/setdef/RDoculous/releases/tag/v0.12.1
[0.12.0]: https://github.com/setdef/RDoculous/releases/tag/v0.12.0
[0.11.1]: https://github.com/setdef/RDoculous/releases/tag/v0.11.1
[0.11.0]: https://github.com/setdef/RDoculous/releases/tag/v0.11.0
[0.10.4]: https://github.com/setdef/RDoculous/releases/tag/v0.10.4
[0.10.3]: https://github.com/setdef/RDoculous/releases/tag/v0.10.3
[0.10.2]: https://github.com/setdef/RDoculous/releases/tag/v0.10.2
[0.10.1]: https://github.com/setdef/RDoculous/releases/tag/v0.10.1
[0.10.0]: https://github.com/setdef/RDoculous/releases/tag/v0.10.0
[0.9.2]: https://github.com/setdef/RDoculous/releases/tag/v0.9.2
[0.9.1]: https://github.com/setdef/RDoculous/releases/tag/v0.9.1
[0.9.0]: https://github.com/setdef/RDoculous/releases/tag/v0.9.0
[0.8.2]: https://github.com/setdef/RDoculous/releases/tag/v0.8.2
[0.8.1]: https://github.com/setdef/RDoculous/releases/tag/v0.8.1
[0.8.0]: https://github.com/setdef/RDoculous/releases/tag/v0.8.0
[0.7.3]: https://github.com/setdef/RDoculous/releases/tag/v0.7.3
[0.7.2]: https://github.com/setdef/RDoculous/releases/tag/v0.7.2
[0.7.1]: https://github.com/setdef/RDoculous/releases/tag/v0.7.1
[0.7.0]: https://github.com/setdef/RDoculous/releases/tag/v0.7.0
[0.6.0]: https://github.com/setdef/RDoculous/releases/tag/v0.6.0
[0.5.4]: https://github.com/setdef/RDoculous/releases/tag/v0.5.4
[0.5.3]: https://github.com/setdef/RDoculous/releases/tag/v0.5.3
[0.5.2]: https://github.com/setdef/RDoculous/releases/tag/v0.5.2
[0.5.1]: https://github.com/setdef/RDoculous/releases/tag/v0.5.1
[0.5.0]: https://github.com/setdef/RDoculous/releases/tag/v0.5.0
[0.4.1]: https://github.com/setdef/RDoculous/releases/tag/v0.4.1
[0.4.0]: https://github.com/setdef/RDoculous/releases/tag/v0.4.0
[0.3.1]: https://github.com/setdef/RDoculous/releases/tag/v0.3.1
[0.3.0]: https://github.com/setdef/RDoculous/releases/tag/v0.3.0
[0.2.0]: https://github.com/setdef/RDoculous/releases/tag/v0.2.0
[0.1.9]: https://github.com/setdef/RDoculous/releases/tag/v0.1.9
[0.1.8]: https://github.com/setdef/RDoculous/releases/tag/v0.1.8
[0.1.7]: https://github.com/setdef/RDoculous/releases/tag/v0.1.7
[0.1.6]: https://github.com/setdef/RDoculous/releases/tag/v0.1.6
[0.1.5]: https://github.com/setdef/RDoculous/releases/tag/v0.1.5
[0.1.4]: https://github.com/setdef/RDoculous/releases/tag/v0.1.4
[0.1.3]: https://github.com/setdef/RDoculous/releases/tag/v0.1.3
[0.1.2]: https://github.com/setdef/RDoculous/releases/tag/v0.1.2
[0.1.1]: https://github.com/setdef/RDoculous/releases/tag/v0.1.1
[0.1.0]: https://github.com/setdef/RDoculous/releases/tag/v0.1.0
