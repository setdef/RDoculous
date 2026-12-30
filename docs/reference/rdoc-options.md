<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# RDoc's options

RDoculous reads the options that `rdoc` reads, from `.rdoc_options` at [the project's root](settings.md#the-projects-root), and gives each to RDoc, which does with it what it does for `rdoc`. The file is optional. It's written in YAML:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
markup: markdown
visibility: :private
autolink_excluded_words:
- Shop
```
<!-- SPDX-SnippetEnd -->

With these options, RDoc reads comments as Markdown, documents private methods, and doesn't link the word "Shop" to the class. [RDoc's documentation of its options](https://ruby.github.io/rdoc/RDoc/Options.html) says what each does. If you run `rdoc` with options on its command line, `rdoc --write-options` with the same ones writes the file.

- **Each version has its own options,** from the file as the version has it. You can't change the options of a release that you've tagged, unlike [the settings](settings.md#how-rdoculous-reads-the-file), which apply to every version. In a Git repository, commit the file, or trunk doesn't have it.
- **A path in the options starts from the project's root,** and one that leads out of it has no effect.
- **Options that RDoc can't read stop the build** when they're trunk's. For a release, RDoculous prints the reason, and builds the docs with RDoc's defaults:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```text
  rdoculous: v1.0.0: leaving out RDoc's options, since RDoc can't read .rdoc_options: Tried to load unspecified class: Regexp
  ```
  <!-- SPDX-SnippetEnd -->

## Options that have a setting

A setting of RDoculous counts over the option for the same thing, in every version. Without the setting, each version has what its options give.

| Option | Setting | On your site |
| - | - | - |
| `title` | [`name`](settings.md#name) | The title of each page of the version, before the version, as in "class Cart - Shop v1.2.0". The title that trunk has is also the project's name, which is on the front page and on the pages of a release without a title. |
| `main_page` | [`main-page`](settings.md#main-page) | The first page of the version's docs, `index.html`. The file has a page even when RDoc wouldn't choose it, as when a `.document` doesn't list it. When the version doesn't have the file, or the option gives a class, the docs open with the README. |
| `canonical_root` | [`canonical-root`](settings.md#canonical-root) | The root of [the address that search engines should show](settings.md#canonical-root) for each page of the version. The version's folder comes after the root, as in `https://example.com/docs/v1.2/Cart.html`, since the page is in that folder. The front page has an address only with the setting. |

## Options that differ on your site

| Option | What your site has |
| - | - |
| `footer_content` | RDoc's footer with your links, but only in the default theme. `folio` and `kumiko` have footers of their own. |
| `generator_name` | One of [RDoculous's themes](settings.md#theme), whose default is RDoc's, `aliki`. RDoculous doesn't have `darkfish` or the theme of a gem, and prints a line when the option gives one. |
| `locale_name`, `locale_dir` | Pages that give the language of `locale_name` to browsers, with text that isn't translated. RDoc translates text only when the gettext gem is installed, and RDoculous doesn't have it. |
| `op_dir` | The folder that [`--output`](command.md) gives |
| `encoding` | Pages in UTF-8. RDoculous prints a line when the option gives another encoding. RDoc reads a file as UTF-8 too, unless a comment at its start gives another encoding. When the option isn't UTF-8, `charset` has no effect either. |
| `exclude` | [Docs of the files](site.md#files-that-get-pages) that no pattern in the list matches. `rdoc` matches each regular expression against a file's whole path on your computer, such as `/home/you/shop/lib/shop.rb`. RDoculous matches it against the path from the project's root, with a slash before it, such as `/lib/shop.rb`, so `exclude: [tmp]` doesn't leave out a project in `/tmp/shop`. |
| `static_path` | Copies of the files at these paths and in the folders at them, as `rdoc --copy-files` makes them: with `static`, the file `static/img/logo.png` is at `img/logo.png` in the version's folder. RDoc itself takes only whole paths in `.rdoc_options`, such as `/home/you/shop/static`. |
| `warn_missing_rdoc_ref` | RDoc's warning of an `rdoc-ref:` whose name it can't find, and [the link check](settings.md#check-links) then stops the build. With `false`, a version has neither, as when its comments give names of classes in another gem. |
| `page_dir` | A page for each file in the folder that RDoc reads as a page, also when a `.document` above the folder doesn't list it. The rest of the project has docs too, though `rdoc` without arguments then documents that folder alone. The address of such a page leaves the folder out, as with `rdoc`, so with `page_dir: guides`, `guides/start.md` is at `start_md.html`. When a file at the project's root has the same name, the page keeps its folder. In a comment or an `.rdoc` file, a link can leave the folder out or have it. Patterns in the settings always have it. |

## Options in `RDOCOPT`

A build also takes the options in the environment variable `RDOCOPT`, as `rdoc` does, and applies them to every version:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
RDOCOPT="--exclude vendor --show-hash" rdoculous build
```
<!-- SPDX-SnippetEnd -->

They count over the options in `.rdoc_options`, and [a setting](#options-that-have-a-setting) counts over both. As in the file, `--exclude` matches [the path from the project's root](#options-that-differ-on-your-site). With `--quiet`, a build doesn't print [RDoc's counts](command.md#output), and still prints its progress and its errors. An option at the end of the variable that lacks its value, such as `--main`, is ignored, and the build prints "invalid options: --main", as `rdoc` does.

### Options that a site can't follow

A build leaves out each option in this table, and prints a line that says which and why, once for all versions:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: leaving out --encoding ISO-8859-1 in RDOCOPT, since a site's pages are in UTF-8
```
<!-- SPDX-SnippetEnd -->

The line has the option's long name, also when the variable has a short one, such as `-C` for `--coverage-report`.

| In `RDOCOPT` | What your site has |
| - | - |
| `--format` with a format other than `aliki` or `ri` | One of [RDoculous's themes](settings.md#theme) |
| `--ri`, `--ri-site`, `--format ri` | HTML pages, and no docs for `ri` |
| `--encoding` with an encoding other than UTF-8 | Pages in UTF-8 |
| `--pipe` | Pages of your project's files, not of what's on standard input |
| `--dry-run`, `--coverage-report` | Its files, written. [RDoc's counts](command.md#output) show how much of your code has comments. |
| `--server` | Its files, written, for a web server of your choice |
| `--write-options` | Its files, written. `rdoc --write-options` writes `.rdoc_options`. |

`--op`, `--root`, and `--template` have no effect, and the build says nothing of them. The site goes into the folder that [`--output`](command.md) gives, and its docs are of [the project's root](settings.md#the-projects-root).

### Options that stop a build

A build stops with status 1, and leaves the output folder as it was, in two cases:

- **RDoc refuses an option or a value,** as with `--format nope` or `--exclude [`:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```text
  rdoculous: RDoc refuses an option in RDOCOPT: invalid argument: --format nope
  ```
  <!-- SPDX-SnippetEnd -->

- **An option ends `rdoc` before it reads a file,** as `--help` and `--version` do. RDoc prints what it prints for the option, and then the build says:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```text
  rdoculous: wrote no site, since an option in RDOCOPT ends rdoc before it reads a file, as --help and --version do
  ```
  <!-- SPDX-SnippetEnd -->
