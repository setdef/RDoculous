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

Before the first release, `latest/` has trunk's docs. The [`versions`](settings.md#versions) and [`root`](settings.md#root) settings change which of these folders the site has. A version [with nothing to document](settings.md#which-versions-have-docs) doesn't have a folder.

RDoculous adds nothing to a page that loads from another server. A page loads only what you put on it, such as an image at another address, or a video that GitHub hosts. To see diagrams, [open the site through a web server](../how-to/check-your-docs.md#look-at-the-site-on-your-computer): browsers don't load the script that draws them from a file on disk.

### The sites of several gems

With [`gems`](settings.md#gems) in the settings, the output folder has a site for each gem, and what they share:

| Path | Contents |
| - | - |
| `index.html` | The list of the gems, with each one's name, its latest version, and the summary that this version's gemspec has, in the order of the names. A gem [without docs](settings.md#which-versions-have-docs) is there without a version, and its link opens a front page that says so. |
| `shop-cart/` | The site of the gem in the folder `shop-cart`, with the folders above; one for each gem |
| `rdoculous-X.Y.Z/` | What the pages of all the sites load: the scripts that draw math and diagrams, about 6.5 MB, and the files of the themes that you use. `X.Y.Z` is the version of RDoculous. |
| `llms.txt`, `index.md` | The list of the gems, for AI agents |
| `created.rid` | The file by which RDoculous and RDoc recognize an output folder |

- **Each site is about one gem.** Its search, its sidebar, and its versions have nothing of the others, and it doesn't link to them or to the list.
- **The sites need the folder `rdoculous-X.Y.Z/` beside them.** Publish it with them, and keep it until each site that an older RDoculous built is replaced: such a site loads the folder with that version.
- **The color scheme that a reader chooses on one page** [counts on every site](settings.md#theme) and on the list.
- **`rdoculous.json` in a gem's site** has what the list says about the gem. A build with [`--keep-going`](command.md#--keep-going) reads it when it keeps the site that a gem had.

#### One gem alone

A build in a gem's folder writes that gem's site alone. It has `libraries/`, and `theme/` for the `folio` and `kumiko` themes, as the site of a project with one gem does, so it works anywhere, also in the place of the gem's site from a whole build. The other sites don't change, whichever version of RDoculous built it.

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

With the path of a folder, RDoc leaves out what is hidden inside it. An `:include:` of a hidden file puts its text on the page. RDoculous reads a symbolic link only when its path has the same hidden names as the path of the file that it leads to, so it leaves out a `settings.txt` that leads to `.env`.

A link or an image isn't enough: [the build stops at it](../how-to/fix-a-build-that-stops.md#leads-to--a-hidden-file).

In a Git repository, a link copies a hidden file that you've committed, as it does any other.

### Outside a Git repository

When no Git repository holds the folder, or Git isn't on `PATH`, the site has trunk's docs alone, [built from the files on disk](../explanation/your-code.md#what-it-could-publish-by-accident). [The same files get pages](#files-that-get-pages) as in a repository, committed or not. RDoculous says so before it builds. It copies the whole folder into a temporary one for RDoc to read, so a build needs as much free disk as the folder takes up.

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

The build finishes and doesn't mention such names, as with `rdoc`. Build the site that you publish on Linux, as CI services do: there, it has every folder and file, and works on any server.

## Files for AI agents

- **Every page has a Markdown copy** at its address with `.md` in place of `.html`, such as `Shop/Cart.md`. Its first line gives the project and the version, and says when another version is the latest. Its links lead to other Markdown copies. No link in a copy runs a script. A link that the page of a Markdown file leaves out, such as an `ftp:` one, is only its text in the copy. The copy of a page with hundreds of lists inside each other has a link to the page in place of the text. The copy of a class lists every signature first, and links each method to its lines on GitHub, GitLab.com, or Codeberg, when the repository's remote is there.
- **The list of [several gems](#the-sites-of-several-gems)** has a Markdown copy too, `index.md`, and an `llms.txt` that leads to each gem's.
- **Every version has an `llms.txt`,** in the format of [the llms.txt proposal](https://llmstxt.org/), with a link to each copy in the order of the sidebar.
- **The project's summary is in each `llms.txt`** when the project's root has one gemspec, whose `summary` is a plain string.

When a page links to a file of yours at the address of a Markdown copy, such as `guide_md.md`, your file is there in place of the copy, and the links to the copy lead to it.

## License notices

A site has files from RDoculous and from other projects, all under licenses that let you publish them as long as their notices stay. RDoculous writes each notice beside the files that it's for, such as `rdoculous-license.txt` and `aliki-license.txt` in a version's folder, and `licenses/` in `libraries/`. Publish them with the rest. [Your text stays under your license.](../../README.md#license)

## What the search finds

The search finds classes, modules, constants, and methods. It doesn't find guides or source files; the sidebar lists those.

## The output folder

A build writes into a hidden folder beside the output folder, and moves the files into place once everything has built and the links are checked. A build that fails leaves the old site as it was, or a new folder with only `created.rid` in it. Only a build that [couldn't put the site in place](../how-to/fix-a-build-that-stops.md#couldnt-put-the-site-in-place) can leave a mix of the old site and the new one, until the next build.

The name of the hidden folder starts with `.rdoculous-`. On Windows, it can stay after the build when another program has something in it open. No later build uses it, so you can delete it.

A build never deletes files from the output folder, so a file that you add, such as a `CNAME`, stays. So do the folders of versions that the site no longer has, until you delete them.

A build writes over an old site as `rdoc` does. When a folder in the output folder is a symbolic link, the files go into the folder that it leads to. On a disk that ignores case, a name that changes only in case, as from `docs/Guides/` to `docs/guides/`, can stay the old one in the output folder, and links to it then lead nowhere on a server that tells case apart. A build into a new folder has the right names.
