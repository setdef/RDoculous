<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# The site

`rdoculous build` writes a folder of static files that any web server can serve. This page says which of a project's files reach the site, and where each one is.

## Folders

With no settings, the site of a project whose latest release is `v1.2.3` has:

| Path | Contents |
| - | - |
| `index.html` | The front page, which lists the versions |
| `trunk/` | The docs of the commit that `HEAD` points to |
| `v1.2/` | The docs of the highest release of that minor version; one such folder for each |
| `latest/` | The docs of the latest release again, [at an address that stays the same from release to release](../explanation/versions.md#trunk-and-latest) |
| `libraries/` | The scripts that draw math and diagrams, about 6.5 MB |
| `theme/` | The style sheets, scripts, and fonts of the `folio` and `kumiko` themes, when you use one |
| `llms.txt`, `index.md` | The list of versions, for AI agents |
| `created.rid` | The file by which RDoculous and RDoc recognize an output folder |

Before the first release, `latest/` has trunk's docs. The [`versions`](settings.md#versions) and [`root`](settings.md#root) settings change which of these folders the site has.

RDoculous adds nothing to a page that loads from another server. A page loads only what you put on it, such as an image at another address, or a video that GitHub hosts. To see diagrams, [open the site through a web server](../how-to/check-your-docs.md#look-at-the-site-on-your-computer): browsers don't load the script that draws them from a file on disk.

## Files that get pages

In a Git repository, RDoculous reads only committed files in [the project's root](settings.md#the-projects-root), which is the repository's unless a folder has settings, and skips symbolic links and submodules. Of those, each version has docs of the files that `rdoc` would choose in a checkout of the version, when you run it without arguments:

| Files, in any folder | In the site |
| - | - |
| Ruby files (`.rb`, `.rbw`), C files (such as `.c`, `.h`, and `.cpp`), and RBS signatures (`.rbs`) | A page for each class and module |
| Markdown files (`.md`, `.markdown`) and RDoc files (`.rdoc`) | A page for each |
| Any other text file, such as `LICENSE`, `Rakefile`, or `web/shop.js` | A page with its text, which RDoc reads as RDoc markup |
| A script without an extension, such as `bin/shop`, whose first line runs Ruby | A page for each class and module |
| Images and other files that aren't text, and `.svg`, `.eps`, `.erb`, and `.yml` files | Nothing, unless a page links to the file or shows it |

RDoc leaves out these, whatever they are:

- **Tests:** every folder called `test` or `spec`, at any depth, `lib/shop/test/` included.
- **Hidden files and folders,** those whose name starts with a dot.
- **A folder with docs that `rdoc` or RDoculous wrote,** which has the file `created.rid`.
- **Gemspecs and backups:** files that end with `.gemspec`, `.bak`, `.orig`, `.rej`, or `~`.

### Choose the files yourself

- **A `.document` file in a folder** lists the files and folders in it that have docs, and RDoc leaves out the rest of that folder. It can list hidden files, too. Write a path or a pattern on each line, from the folder that the `.document` is in, and a comment after a `#`.
- **`exclude` in [RDoc's options](rdoc-options.md#options-that-differ-on-your-site)** leaves out what its patterns match, and `apply_default_exclude: false` brings back the gemspecs and backups.
- **[The settings](settings.md) add to RDoc's choice, and take from it.** They're for every version, those that you've released too, where the other two are part of each version. [`section`](settings.md#section) gives pages to more files, and [`exclude`](settings.md#exclude) leaves files out.

The README at the project's root has a page also when a `.document` doesn't list it, because it's [the version's first page](settings.md#main-page).

[How to keep files out of your docs](../how-to/keep-files-out.md) helps you choose between them.

### Files without a page

A file that a page links to or shows, such as an image, is copied to the site. Files that no page uses aren't, unless [`static_path` in RDoc's options](rdoc-options.md#options-that-differ-on-your-site) copies them.

A link to a file with a page leads to the page. When [`with-files`](settings.md#section) gives the file that page, the file is copied too for what stays on it: an image that shows it, and a URL in a comment's raw HTML.

An `:include:` in a comment or an `.rdoc` file puts the text of another file into the page, as with `rdoc`. RDoc looks for that file from the folder of the file with the `:include:`, then from each folder that [`rdoc_include`](rdoc-options.md) lists, and then from the project's root. The file can be any that RDoculous reads, with a page or without, and an `:include:` alone doesn't copy it to the site.

For a file of a type in [`with-files`](settings.md#section) whose bytes aren't text, the build leaves out the page and names the file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: trunk: leaving out the page of examples/shop/logo.png, whose bytes aren't text
```
<!-- SPDX-SnippetEnd -->

When RDoc can't parse a file, RDoculous leaves the file out, prints why, and goes on:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: v2: leaving out sig/broken.rbs, which RDoc can't parse: 1:6...1:7: Syntax error: …
```
<!-- SPDX-SnippetEnd -->

RDoculous leaves out a page in the same way when it has hundreds of lists inside each other, too deep for RDoc to follow. RDoc can find that many in a long file of another markup, such as AsciiDoc, and `rdoc` stops there with "stack level too deep".

### Hidden files

A hidden file has a name that starts with a dot, or is in a folder whose name does. Outside a Git repository, such a file can be private, as `.env` often is. There, a hidden file is on your site only when:

- a `.document` file lists it
- the `path` of a [`section`](settings.md#section) or a [`group`](settings.md#group) covers it and [has its hidden names written out](settings.md#patterns), as `.github/**` has for `.github/notes.md`
- [`main-page`](settings.md#main-page), or [`main_page` in RDoc's options](rdoc-options.md#options-that-have-a-setting), has its path
- [`page_dir`](rdoc-options.md#options-that-differ-on-your-site) has the path of the hidden folder that it's in
- [`static_path`](rdoc-options.md#options-that-differ-on-your-site) has its path, or that of the hidden folder that it's in
- [`style-sheet`](settings.md#style-sheet) has its path

With the path of a folder, RDoc leaves out what is hidden inside it. An `:include:` of a hidden file puts its text on the page.

A link or an image isn't enough: [the build stops at it](../how-to/fix-a-build-that-stops.md#leads-to--a-hidden-file).

In a Git repository, a link copies a hidden file that you've committed, as it does any other.

### Outside a Git repository

When no Git repository holds the folder, or Git isn't on `PATH`, the site has trunk's docs alone, [built from the files on disk](../explanation/your-code.md#what-it-could-publish-by-accident). [The same files get pages](#files-that-get-pages) as in a repository, committed or not. RDoculous says so before it builds.

[The settings file](settings.md) works as in a repository, except that `style-sheet` and `version-index` take a file in the folder, committed or not.

## Addresses in a version

A page keeps its file's folders, and the dots in their names and the file's become underscores.

| In the project | In the version's folder |
| - | - |
| The main page, such as `README.md` | `index.html`, and also `README_md.html` |
| `docs/guide.md` | `docs/guide_md.html` |
| `docs/v1.x/old.md` | `docs/v1_x/old_md.html` |
| `guides/start.md`, with [`page_dir: guides` in RDoc's options](rdoc-options.md#options-that-differ-on-your-site) | `start_md.html` |
| The heading `## Set up` in `docs/guide.md` | `docs/guide_md.html#set-up`, and also `docs/guide_md.html#label-Set+up` |
| `examples/app.rb`, when a `section` gives it a page | `examples/app_rb.html` |
| The class `Shop::Cart` | `Shop/Cart.html` |
| The method `Shop::Cart#add` | `Shop/Cart.html#method-i-add` |
| The class method `Shop::Cart.open` | `Shop/Cart.html#method-c-open` |
| A folder that has pages, such as `docs/` | `docs/index.html`, a list of its pages, or `docs/index.folder.html` when there is a class `Docs::Index` |
| A copied file, such as `docs/v1.x/logo.svg` | `docs/v1.x/logo.svg`, unchanged |

In a link, write an escape for each character of a name that means something else in a URL, such as `%3F` for `?`: the page of `docs/ready?.md` is at `docs/ready%3F_md.html`.

In your Markdown, link to the files, not to these addresses: [a link to `docs/guide.md` leads to its page](markdown.md#links-and-images). To link to a class, use its address, relative to the page: a link to `lib/shop/cart.rb` leads to a copy of the file, not to `Shop::Cart`.

In a comment or an `.rdoc` file, an address leads from the comment's page, as with `rdoc`. One that starts with `/` leads from [the project's root](settings.md#the-projects-root) when a file is there, so `rdoc-image:/docs/chart.png` shows that image from a comment on any class. When there is no such file, or you [exclude](settings.md#exclude) it, the address leads from the root of your website, as with `rdoc`. So `{About us}[/about.html]` can lead to a page outside your docs, and RDoculous doesn't check that the page is there. To link to a heading of a Markdown file from any class, write `docs/guide.md@Set+up`, or `{setting up}[rdoc-ref:docs/guide.md@Set+up]` to choose the words.

## Disks that ignore case

The disks of macOS and Windows usually ignore case: `Docs` and `docs` are one name there. A project with the module `Docs` and pages in `docs/` needs a folder of each name, and such a disk has one folder for both. On a server that tells case apart, as most do, the links to one of the two lead nowhere. Of two files whose names differ only in case, such as the pages of the classes `Shop::Api` and `Shop::API`, the site has only one.

The build finishes and puts the site in place, and prints each pair, with the versions that it's in:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: this disk ignores case, so each of these pairs of folders is one folder on it. On a server that tells case apart, as most do, links to one folder of each pair lead nowhere. A build on Linux, as in CI, gives a site that works everywhere:
  Docs/ and docs/, in trunk and v1.2.0
rdoculous: this disk ignores case, so each of these pairs of files is one file on it, and the site has only one of the two. On a server that tells case apart, as most do, links to one of each pair lead nowhere. A build on Linux, as in CI, gives a site that works everywhere:
  Shop/API.html and Shop/Api.html, in trunk
```
<!-- SPDX-SnippetEnd -->

Each path is from the folder of a version, such as `trunk/`.

## Files for AI agents

- **Every page has a Markdown copy** at its address with `.md` in place of `.html`, such as `Shop/Cart.md`. Its first line gives the project and the version, and says when another version is the latest. Its links lead to other Markdown copies. The copy of a page with hundreds of lists inside each other has a link to the page in place of the text. The copy of a class lists every signature first, and links each method to its lines on GitHub, GitLab.com, or Codeberg, when the repository's remote is there.
- **Every version has an `llms.txt`,** in the format of [the llms.txt proposal](https://llmstxt.org/), with a link to each copy in the order of the sidebar.
- **The project's summary is in each `llms.txt`** when the project's root has one gemspec, whose `summary` is a plain string.

When a page links to a file of yours at the address of a Markdown copy, your file is there and the page has no copy. RDoculous prints which.

## License notices

A site has files from RDoculous and from other projects, all under licenses that let you publish them as long as their notices stay. RDoculous writes each notice beside the files that it's for, such as `rdoculous-license.txt` and `aliki-license.txt` in a version's folder, and `licenses/` in `libraries/`. Publish them with the rest. [Your text stays under your license.](../../README.md#license)

## What the search finds

The search finds classes, modules, constants, and methods. It doesn't find guides or source files; the sidebar lists those.

## The output folder

A build writes into a hidden folder beside the output folder, and moves the files into place once everything has built and the links are checked. A build that fails leaves the old site as it was, or a new folder with only `created.rid` in it. Only a build that [couldn't put the site in place](../how-to/fix-a-build-that-stops.md#couldnt-put-the-site-in-place) can leave a mix of the old site and the new one, until the next build.

The name of the hidden folder starts with `.rdoculous-`. On Windows, it can stay after the build when another program has something in it open. No later build uses it, so you can delete it.

A build never deletes files from the output folder, so a file that you add, such as a `CNAME`, stays. So do the folders of versions that the site no longer has, until you delete them.

When a page's name changes only in case, as after you rename `docs/Usage.md` to `docs/usage.md`, a disk that ignores case takes the old file and the new one for one file, and the build gives it the new name. It gives a folder its new name in the same way, and a file that you added to the folder stays in it, under the name that you gave it. On Windows, [a folder that another program is using keeps its old name](../how-to/fix-a-build-that-stops.md#when-the-build-works-but-the-site-is-wrong) until the next build. A disk that tells case apart has the old page beside the new one, until you delete it.
