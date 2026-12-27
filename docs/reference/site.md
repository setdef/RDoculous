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

In a Git repository, RDoculous reads only committed files in [the project's root](settings.md#the-projects-root), which is the repository's unless a folder has settings, and skips symbolic links and submodules.

| Files | In the site |
| - | - |
| `.md` and `.rdoc` files at the project's root, and at any depth in `doc/` and `docs/` | A page for each |
| `.md` and `.rdoc` files in the folder that [`page_dir` in RDoc's options](rdoc-options.md#options-that-differ-on-your-site) gives | A page for each |
| The README at the root, also as `README.markdown`, `README.txt`, or `README` | A page, which is also the version's main page |
| `.rb` files in `lib/` and `.rbs` files in `sig/` | A page for each class and module |
| Any other file | Nothing, unless a page links to it or shows it, or a [`section`](settings.md#section) gives it a page |

A file that a page links to or shows, such as an image or a `LICENSE`, is copied to the site. Files that no page uses aren't, unless [`static_path` in RDoc's options](rdoc-options.md#options-that-differ-on-your-site) copies them.

An `:include:` in a comment or an `.rdoc` file puts the text of another file into the page, as with `rdoc`. RDoc looks for that file from the folder of the file with the `:include:`, then from each folder that [`rdoc_include`](rdoc-options.md) lists, and then from the project's root. The file can be any that RDoculous reads, with a page or without, and an `:include:` alone doesn't copy it to the site.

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

### Outside a Git repository

When no Git repository holds the folder, or Git isn't on `PATH`, the site has trunk's docs alone, [built from the files on disk](../explanation/your-code.md#what-it-could-publish-by-accident). RDoculous reads the files that `rdoc` would: those that each folder's `.document` lists, hidden ones too, or else every file that RDoc can parse, without hidden files, `test/`, `spec/`, and what `exclude` in `.rdoc_options` covers. It says so before it builds.

[The settings file](settings.md) works as in a repository, except that `style-sheet` and `version-index` take a file in the folder, committed or not.

### Hidden files

A hidden file has a name that starts with a dot, or is in a folder whose name does. Outside a Git repository, such a file can be private, as `.env` often is. There, a hidden file is on your site only when:

- a `.document` file lists it
- [`main-page`](settings.md#main-page), or [`main_page` in RDoc's options](rdoc-options.md#options-that-have-a-setting), has its path
- a [`section`](settings.md#section) covers it, has its type in `with-files`, and [has its hidden names written out](settings.md#patterns) in the pattern, as `section "Settings" path=".config/**" with-files="rb"` has for `.config/shop.rb`
- [`static_path`](rdoc-options.md#options-that-differ-on-your-site) has its path, or that of the hidden folder that it's in
- [`style-sheet`](settings.md#style-sheet) has its path

With the path of a folder, RDoc leaves out what is hidden inside it. An `:include:` of a hidden file puts its text on the page.

A link or an image isn't enough: [the build stops at it](../how-to/fix-a-build-that-stops.md#leads-to--a-hidden-file).

In a Git repository, a link copies a hidden file that you've committed, as it does any other.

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

In your Markdown, link to the files, not to these addresses: [a link to `docs/guide.md` leads to its page](markdown.md#links-and-images). To link to a class, use its address, relative to the page: a link to `lib/shop/cart.rb` leads to a copy of the file, not to `Shop::Cart`.

In a comment or an `.rdoc` file, an address leads from the comment's page, as with `rdoc`. One that starts with `/` leads from [the project's root](settings.md#the-projects-root) when a file is there, so `rdoc-image:/docs/chart.png` shows that image from a comment on any class. When there is no such file, or you [exclude](settings.md#exclude) it, the address leads from the root of your website, as with `rdoc`. So `{About us}[/about.html]` can lead to a page outside your docs, and RDoculous doesn't check that the page is there. To link to a heading of a Markdown file from any class, write `docs/guide.md@Set+up`, or `{setting up}[rdoc-ref:docs/guide.md@Set+up]` to choose the words.

## Files for AI agents

- **Every page has a Markdown copy** at its address with `.md` in place of `.html`, such as `Shop/Cart.md`. Its first line gives the project and the version, and says when another version is the latest. Its links lead to other Markdown copies. The copy of a class lists every signature first, and links each method to its lines on GitHub, GitLab.com, or Codeberg, when the repository's remote is there.
- **Every version has an `llms.txt`,** in the format of [the llms.txt proposal](https://llmstxt.org/), with a link to each copy in the order of the sidebar.
- **The project's summary is in each `llms.txt`** when the project's root has one gemspec, whose `summary` is a plain string.

When a page links to a file of yours at the address of a Markdown copy, your file is there and the page has no copy. RDoculous prints which.

## License notices

A site has files from RDoculous and from other projects, all under licenses that let you publish them as long as their notices stay. RDoculous writes each notice beside the files that it's for, such as `rdoculous-license.txt` and `aliki-license.txt` in a version's folder, and `licenses/` in `libraries/`. Publish them with the rest. [Your text stays under your license.](../../README.md#license)

## What the search finds

The search finds classes, modules, constants, and methods. It doesn't find guides or source files; the sidebar lists those.

## The output folder

A build writes into a hidden folder beside the output folder, and moves the files into place once everything has built and the links are checked. A build that fails leaves the old site as it was, or a new folder with only `created.rid` in it.

A build never deletes files from the output folder, so a file that you add, such as a `CNAME`, stays. So do the folders of versions that the site no longer has, until you delete them.
