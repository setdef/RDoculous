<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# The settings file

RDoculous reads a project's settings from `.config/rdoculous/config.kdl`, at [the project's root](#the-projects-root). The file is optional, and so is every setting in it. It's written in [KDL](https://kdl.dev/), version 2. To build with another file in its place, give [the command](command.md) [`--config`](command.md#--config-file).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
name "Shop"
theme "folio"

exclude "AGENTS.md" "docs/drafts"

section "Guides" path="docs/**"
section "Examples" path="examples/**" with-files="rb"
```
<!-- SPDX-SnippetEnd -->

RDoculous also reads [the options of RDoc in `.rdoc_options`](rdoc-options.md), as each version has them.

| Setting | What you choose with it | Default |
| - | - | - |
| [`name`](#name) | The project's name | The `title` in [RDoc's options](rdoc-options.md#options-that-have-a-setting), or else the name of the project's folder |
| [`main-page`](#main-page) | The first page of each version's docs | The `main_page` in [RDoc's options](rdoc-options.md#options-that-have-a-setting), or else the README |
| [`exclude`](#exclude) | Files that the site leaves out | None |
| [`hide`](#hide) | Pages that the sidebar leaves out | None |
| [`section`](#section) | How the sidebar groups pages, and which more files get pages | One section, Pages |
| [`call`](#call) | What the sidebar calls a page or folder | Titles and folder names |
| [`tags`](#tags) | Which tags are releases | `"v*"` |
| [`versions`](#versions) | Which releases have docs | `minor` |
| [`oldest-version`](#oldest-version) | The lowest version that has docs | No limit |
| [`root`](#root) | What is at the site's root | `index` |
| [`theme`](#theme) | The look of the pages | `aliki` |
| [`style-sheet`](#style-sheet) | A CSS file of yours for every page | None |
| [`version-index`](#version-index) | A template of yours for the front page | A plain list of versions |
| [`check-links`](#check-links) | Whether a broken link or image fails the build | `#true` |
| [`canonical-root`](#canonical-root) | The address that search engines should show | The `canonical_root` in [RDoc's options](rdoc-options.md#options-that-have-a-setting), or else none |
| [`gems`](#gems) | Which folders are gems, each with a site | One site for the project |
| [`gem-index`](#gem-index) | A template of yours for the list of gems | A plain list of gems |

## The project's root

In a Git repository, the project's root is the nearest folder with a `.config/rdoculous/config.kdl`, committed or not, from the folder where you run `rdoculous build` up to the repository's root. When no folder has one, it's the repository's root. [Outside a Git repository](site.md#outside-a-git-repository), it's the folder where you run the command.

- **Every path in the settings starts from the project's root,** even when you give the file with [`--config`](command.md#--config-file), which replaces the settings and not the root.
- **The root is the same folder in every version.** RDoculous never publishes a file from outside it: [the docs come from the files in the folder](site.md#files-that-get-pages).
- **A link out of the root leads to the repository's host,** [when that's GitHub, GitLab.com, or Codeberg](markdown.md#links-and-images).
- **A release whose commit doesn't have the folder isn't on the site.** The build prints which release it leaves out.

In a repository that holds several gems, [`gems`](#gems) in the settings at the root gives each a site. The root of a gem's site is the gem's folder.

## How RDoculous reads the file

- **One file is for every version.** RDoculous reads the file as it is on disk, committed or not, and applies it to trunk and to every release, however old.
- **A setting that takes the path of your file needs that file committed.** `style-sheet`, `version-index`, and `gem-index` use the file as it is in the commit that `HEAD` points to.
- **Give each setting once,** except `exclude`, `hide`, `section`, and `call`, which you can repeat.
- **Any mistake stops the build** before it writes a page. RDoculous prints the line of each one:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```text
  rdoculous: .config/rdoculous/config.kdl:1: RDoculous has no setting named nmae
  rdoculous: .config/rdoculous/config.kdl:4: theme takes aliki or folio or kumiko, not "sepia"
  ```
  <!-- SPDX-SnippetEnd -->

Each release of RDoculous includes `rdoculous.schema.kdl`, the [KDL Schema](https://github.com/kdl-org/kdl/blob/main/SCHEMA-SPEC.md) that it checks the file against.

## Patterns

`exclude`, `hide`, `section`, `group`, and `call` take patterns of paths. A pattern starts from [the project's root](#the-projects-root), except inside a section.

| In a pattern | Matches |
| - | - |
| `*` | Any text within one name |
| `**/` | Any folders, or none |
| `?` | One character |
| `[ab]` | One of the characters |
| `{doc,docs}` | Either text |

A wildcard at the start of a name doesn't match a name that starts with a dot.

A pattern that matches a folder covers everything in it, so `docs/drafts` and `docs/drafts/**` mean the same. `call` is the exception: its pattern has to match the page's or the folder's whole path.

Outside a Git repository, a pattern that covers [a hidden file](site.md#hidden-files) isn't enough to give it a page, because the file can be private. The pattern of the `section` or the `group` needs every name in the file's path that starts with a dot, written out:

| The file | Patterns that give it a page | Patterns that only cover it |
| - | - | - |
| `.github/notes.md` | `.github`, `.github/**`, `{.github,docs}/**` | `.git*/**`, `.git{hub,lab}/**` |
| `docs/.draft.md` | `docs/.draft.md` | `docs`, `docs/.*` |

When two sections cover the file, the pattern of the first counts.

## The project

### `name`

The project's name, in the title of every page and on the front page.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
name "Shop"
```
<!-- SPDX-SnippetEnd -->

Without it, the project's name is the `title` that [RDoc's options](rdoc-options.md#options-that-have-a-setting) have on trunk, or else the name of the project's folder. The pages of a release whose options have another title have that one.

### `main-page`

The path of the Markdown or RDoc file that opens each version's docs, as its `index.html`.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
main-page "profile/README.md"
```
<!-- SPDX-SnippetEnd -->

The file has a page even when [RDoc doesn't choose it](site.md#files-that-get-pages). Without the setting, the main page is the `main_page` that [the version's RDoc options](rdoc-options.md#options-that-have-a-setting) have, or else the first of `README.md`, `README.markdown`, `README.rdoc`, `README.txt`, and `README` at [the project's root](#the-projects-root). A version that lacks the file you give opens with that page too.

> [!WARNING]
> RDoculous can't tell a misspelled path from a file that an old version lacks. With a misspelled path, every version opens as if you had given none, and the build says nothing about it.

## What readers find

### `exclude`

Patterns of files to leave out of the site. An excluded file doesn't get a page, [isn't copied when a page links to it](site.md#files-that-get-pages), and doesn't add a class, a method, or a comment to the API reference. As with `rdoc --exclude`, a page or a comment that has an `:include:` of it still shows its text, and a method still shows its type from an excluded signature in `sig/`.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
exclude "AGENTS.md" "docs/drafts" "sig/vendor"
```
<!-- SPDX-SnippetEnd -->

A link to an excluded file leads nowhere, [so it fails the build](../how-to/fix-a-build-that-stops.md#links-to--which-leads-nowhere). To keep such links working, use `hide`.

### `hide`

Patterns of pages to leave out of the sidebar and [of `llms.txt`](site.md#files-for-ai-agents). A hidden page keeps its address, links to it work, and the index page of its folder still lists it.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
hide "CONTRIBUTING.md" "docs/contributors"
```
<!-- SPDX-SnippetEnd -->

### `section`

[A section of the sidebar](../how-to/arrange-the-sidebar.md). The sections come in the order in which you write them.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
section "Guides" path="docs/{how-to,reference}/**" {
    group "Money" path="*/pay*"
}
section "Examples" path="examples/**" mode="files" with-files="rb,js"
section "More"
```
<!-- SPDX-SnippetEnd -->

| Part | Meaning |
| - | - |
| The title | Optional. Without one, the title comes from the pattern: `docs/how-to/**` gives How To. |
| `path` | The pattern of the files whose pages the section lists. A page is in the first section whose pattern covers it. |
| `with-files` | Extensions without the dot, separated by commas or spaces. Case matters. Each file of these types that the section covers gets a page that shows its source, also one of a type that [RDoc leaves out](site.md#files-that-get-pages), such as `.yml`. For a file whose bytes aren't text, the build leaves out the page and names the file. |
| `reference` | `#true`, the default, or `#false` to keep the code in the files that the section covers out of the API reference. Their pages stay. |
| `mode` | `pages`, the default, lists pages by title. `files` lists files and folders by name, as an editor does, and closes the other sections while a reader is on one of its pages. |

- **A section with a `path` gives every `.md`, `.markdown`, and `.rdoc` file it covers a page,** also one that [RDoc leaves out](site.md#files-that-get-pages), such as `test/README.md`. The capitals of `.md` and `.markdown` don't matter, and `with-files` doesn't change these pages. The pages of other files that the pattern covers are in the section too.
- **Outside a Git repository, a hidden file gets a page only when the pattern [has its name written out](#patterns),** with `with-files` too. A section without a `path` doesn't give one to any, though a `group` in it can.
- **A section without a `path` lists every page that no other section covers.** When you don't write one, those pages are in a section titled Pages, after yours.
- **A section without pages doesn't show.**
- **`with-files` takes nothing out of the API reference.** A Ruby file that RDoc chooses has its classes there, and a page with its source. To have the page alone, add `reference=#false`. A file that RDoc leaves out, such as one in `test/`, has the page alone.
- **A section with `reference=#false` and without a `path`** keeps the code in every file that no other section covers out of the API reference.

#### `group`

A folder inside a section, for the section's pages that its pattern covers. Groups come before the section's other pages, in the order in which you write them. A group needs a `path`, and its title is optional, as a section's is.

The pattern starts from the section's folder: the whole folder names before the first wildcard in the section's `path`. In the example, that is `docs/`, so `*/pay*` covers `docs/how-to/pay-by-card.md`.

### `call`

What the sidebar calls a page or a folder. It takes two forms:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
call "docs/reference" "Look it up"
call (regex)#"\s+Example$"# ""
```
<!-- SPDX-SnippetEnd -->

- **With a pattern,** the page or folder that matches is called by the second string, as you wrote it. The first match wins.
- **With `(regex)`,** RDoculous replaces every match of the Ruby regular expression with the second string, where `\1` stands for the first capture. It looks in the text of a page's first heading, or in the name of a source file or folder as you wrote it. Every such `call` applies, in order.

At the top of the file, a `call` applies to every section. Inside a `section` or a `group`, it applies only there, and its pattern starts from the section's folder.

Without a `call`, a page goes by its first heading, a source file by its name without the extension, and a folder by its name. RDoculous turns `_` and `-` in the names of files and folders into spaces and capitalizes each word, except in a section with `mode="files"`.

## Which versions have docs

A release with nothing to document isn't on the site, such as the tag of a commit from before your project had a README or any code. Where [`versions`](#versions) would have chosen it, the next highest release with docs takes its place, and the build prints which one it leaves out:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: leaving out v0.1.0, whose commit has nothing to document
```
<!-- SPDX-SnippetEnd -->

Trunk isn't on the site either when it has nothing to document, as in an empty folder. The build then prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: leaving out trunk, which has nothing to document
```
<!-- SPDX-SnippetEnd -->

Without trunk's docs, the rest of the site can differ:

- **When the only releases with docs are prereleases,** the highest one is the latest version, so `latest/` has its docs.
- **When no docs go to the site's root,** the front page is there, also with [`root`](#root) `latest` or `trunk`.
- **When no version on the site has docs,** the front page says "There are no docs yet." With `versions "trunk"`, that is so even if releases have docs. RDoculous writes this page itself, also when you have a [`version-index`](#version-index) template, and neither a theme nor your style sheet changes its look.

### `tags`

Which Git tags are releases. Give the name of a release's tag with `*` where the version goes. The default is `"v*"`, so `v1.2.0` and `v2.0.0.rc1` are releases.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
tags "shop-cart/v*"
```
<!-- SPDX-SnippetEnd -->

With this setting, the tag `shop-cart/v1.2.0` is a release, and `v1.2.0` and `shop-api/v1.2.0` aren't.

If your tags changed form, give every form:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
tags "shop-cart/v*" "shop_cart/v*"
```
<!-- SPDX-SnippetEnd -->

- **The `*` comes last, and there is one.** A value without it, such as `"shop-cart/v"`, stops the build.
- **The text before the `*` is plain text.** Characters such as `{` and `]` stand for themselves, unlike in a [pattern](#patterns) of paths.
- **A version is what RubyGems reads as one.** A tag such as `shop-cart/vnext` isn't a release.
- **The site calls a release `v` and its version,** whatever its tag. The release of `shop-cart/v1.2.0` is `v1.2.0` in the version switcher and in page titles. Links to its files on the repository's host use the whole tag.
- **Two tags of one version make one release,** of the tag whose whole name sorts last, byte by byte. Of `shop-cart/v1.0.0` and `shop_cart/v1.0.0`, that is `shop_cart/v1.0.0`.
- **A tag in two forms has the version that the first of them gives.**

### `versions`

Which releases have docs. [`tags`](#tags) says which tags are releases.

| Value | The site has |
| - | - |
| `minor` | Trunk, and the highest release of each minor version, in folders such as `v1.2/` |
| `major` | Trunk, and the highest release of each major version, in folders such as `v1/` |
| `patch` | Trunk, and every release, in folders such as `v1.2.0/` |
| `latest-and-trunk` | Trunk, and the latest release in `latest/` |
| `latest` | The latest release alone, in `latest/`, or trunk before there is one |
| `trunk` | Trunk alone |

A version [with nothing to document](#which-versions-have-docs) isn't on the site, whatever the value.

[The latest release is the highest one that isn't a prerelease](../explanation/versions.md#trunk-and-latest). A prerelease has a folder's docs only while it's the highest release that belongs there: `v2.0/` has the docs of `v2.0.0.rc1` until you tag `v2.0.0`.

Changing the value moves releases to other folders, so links to the old folders stop working. Links to `latest/` keep working.

### `oldest-version`

The lowest version that has docs, as RubyGems reads a version, without the `v`.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
oldest-version "1.0.0"
```
<!-- SPDX-SnippetEnd -->

A prerelease is lower than its release, so this leaves out `v1.0.0.rc1` too. This setting never leaves out trunk.

### `root`

What a reader finds at the site's root.

| Value | At the root | The other folders |
| - | - | - |
| `index` | The front page, a list of the versions | `trunk/`, `latest/`, and those of the releases |
| `latest` | The latest release's docs | `trunk/`, and those of the releases |
| `trunk` | Trunk's docs | `latest/`, and those of the releases |

With `latest` or `trunk`, the site has no front page, unless [no docs go to the root](#which-versions-have-docs). The build stops when a file or folder of the docs at the root has the name of a folder that the site needs, such as `latest/` or `v1.2/`.

`root "trunk"` can't go with `versions "latest"`, nor `root "latest"` with `versions "trunk"`: each would put docs at the root that the site doesn't have.

## Appearance

### `theme`

`aliki`, the theme of RDoc itself; `folio`, set like a standards manual, with the index in the margin; or `kumiko`, where a class's page opens with its description and every signature. All three have a light and a dark form. The form that a reader chooses with the button on a page, also when it's the one that their system has, stays until they press the button again. It counts on every site at the same host that RDoculous built, such as all those at `you.github.io`, whichever theme each has, because browsers keep such a choice for a whole host.

### `style-sheet`

The path of a CSS file that every page of every version links after the theme's.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
style-sheet "docs/shop.css"
```
<!-- SPDX-SnippetEnd -->

### `version-index`

The path of an ERB template [to write the front page with](../how-to/replace-the-front-page.md). It has no effect when docs are at [the site's root](#root), or when [no version has docs](#which-versions-have-docs).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
version-index "docs/.front-page.html.erb"
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> [RDoculous runs the Ruby in this template](../explanation/your-code.md#it-reads-and-doesnt-run) when it builds the site. It and [`gem-index`](#gem-index) are the only files of your project whose code a build runs.

## Links

### `check-links`

Whether the build fails when a link in your pages or comments leads to a page, heading, or file that the site doesn't have, or when they show an image whose file the site doesn't have. RDoculous never checks links to other sites, or images on them.

RDoc also makes links of code, such as `row[i]` in a comment, and of names with an `@`, such as `Shop@v7`. [The build fails only at a link that someone meant](../how-to/fix-a-build-that-stops.md#what-counts-as-a-link). It passes over the others. [An image counts](../how-to/fix-a-build-that-stops.md#what-counts-as-an-image) by the `src` of an `<img>`, and by each address in a `srcset`.

In a file of plain text, such as a `Gemfile` or a `LICENSE`, nothing fails the build, since such a file isn't written in RDoc's markup. The files that are have a name that ends with `.rdoc` or `.txt`, or are called `README`.

`check-links #false` turns off the check, for links and images alike.

### `canonical-root`

The address of the site that search engines should show, for [docs that you publish at more than one address](../how-to/publish-your-docs.md#when-your-docs-are-at-two-addresses).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
canonical-root "https://example.com/docs/"
```
<!-- SPDX-SnippetEnd -->

Each page then gives its address under that root in a `<link rel="canonical">`. The address starts with `http` or `https`, and has no query or fragment. A build with this setting writes the latest version's docs twice, so it takes longer.

## Several gems

### `gems`

Patterns of the folders that are gems, for a repository that holds several. [How to document a repository that holds several gems](../how-to/document-several-gems.md) has the steps.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
name "Shop"
theme "folio"

gems "gems/*" "tools/shop-lint" {
  versions "minor"
  exclude "docs/contributors"
}
```
<!-- SPDX-SnippetEnd -->

With this setting, `rdoculous build` at the root builds [a site for each gem, and a list that leads to them](site.md#the-sites-of-several-gems). It doesn't build a site of the root's files.

- **A gem is a folder that a pattern matches and that has a settings file,** `.config/rdoculous/config.kdl`. The file can be empty. The pattern has to match the folder's whole path from the root, as in [Patterns](#patterns), so `gems/*` doesn't match `gems/shop-cart/examples/app`.
- **RDoculous leaves out any other folder that a pattern matches,** and prints it with the reason: it has no settings file, a symbolic link leads to it, or it's in another Git repository, as a submodule is. When no gem is left, the build stops.
- **Each site is in a folder with the name of the gem's folder.** Two gems whose folders have one name stop the build, and so does a gem whose folder has the name of something that RDoculous puts beside the sites, such as `llms.txt`. Capitals don't make a name another one, since some disks ignore them.
- **A pattern can't lead out of the root,** as `../*` does, or give the root itself.
- **When what `gems` takes is wrong,** such as `"."`, `""`, or `7`, RDoculous can't tell which folders are gems. The build then prints the mistakes in the root's file alone and stops, at the root and in every folder below it. A gem built without the settings that the gems share could have files on its site that they leave out.

The block is optional. A setting in it works as if it were in each gem's file, so its paths and patterns start in the gem's folder. When the gem's file has the setting too:

| Setting | What counts for the gem |
| - | - |
| [`exclude`](#exclude), [`hide`](#hide) | Both |
| [`section`](#section) | Both, the gem's first. A page is in the first section that covers it, and the sidebar has the sections in this order. |
| [`call`](#call) | Both, the gem's first |
| Any other | The gem's |

Where a setting can be:

| Setting | In the root's file, outside the block | In the block | In a gem's file |
| - | - | - | - |
| `gems`, `gem-index` | Yes | No | No |
| `name` | The name of the list | No | The gem's name |
| `canonical-root` | The address of the list. Each gem's site is in its folder there. | No | The address of the gem's site |
| `theme`, `style-sheet`, `version-index` | For the list and [for every gem](#for-every-gem) | Yes | Yes |
| Any other | No | Yes | Yes |

A setting in another place is a mistake. The build prints every mistake in any of the files, and stops before it writes a page.

**In a gem's folder,** `rdoculous build` builds that gem alone, with the settings that the root's file has for it. [Its site can take the place of the one from a whole build.](site.md#one-gem-alone) [Outside a Git repository](site.md#outside-a-git-repository), it doesn't look for settings above the gem's folder, so there, build from the root: a gem built alone would have files on its site that only the root's file excludes.

When you give [`--config`](command.md#--config-file) in a gem's folder, the file that you give counts alone. RDoculous doesn't read the root's file, so the site has none of the settings that it has for the gem.

#### For every gem

Outside the block, `theme`, `style-sheet`, and `version-index` are for each gem whose file and block don't have the setting, and their paths start at the root. `version-index` is the template of each gem's front page, and [`gem-index`](#gem-index) that of the list.

### `gem-index`

The path of an ERB template [to write the list of gems with](front-page-template.md#the-list-of-gems). It needs [`gems`](#gems).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
gem-index "docs/.gems.html.erb"
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> [RDoculous runs the Ruby in this template](../explanation/your-code.md#it-reads-and-doesnt-run) when it builds the sites.
