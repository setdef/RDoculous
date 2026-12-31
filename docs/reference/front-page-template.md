<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# The front page template

The [`version-index`](settings.md#version-index) setting takes the path of an [ERB](https://docs.ruby-lang.org/en/master/ERB.html) template, and RDoculous writes the site's `index.html` with it in place of its list of versions. The template is a whole HTML page.

This one has everything that RDoculous's page has but the links in its head:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```erb
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><%= ERB::Util.h(name) %></title>
<%- scheme_scripts.each do |script| -%>
<script src="<%= ERB::Util.h(script) %>"></script>
<%- end -%>
<%- style_sheets.each do |style_sheet| -%>
<link rel="stylesheet" href="<%= ERB::Util.h(style_sheet) %>">
<%- end -%>
<%- if canonical_url -%>
<link rel="canonical" href="<%= ERB::Util.h(canonical_url) %>">
<%- end -%>
<script src="<%= ERB::Util.h(versions.first.folder) %>/rdoculous.js" data-libraries="<%= ERB::Util.h(libraries) %>" defer></script>
</head>
<body class="rdoculous-front-page">
<main>
<h1><%= ERB::Util.h(name) %></h1>
<ul>
<%- versions.each do |version| -%>
<li><a href="<%= ERB::Util.h(version.href) %>"><%= ERB::Util.h(version.name) %></a><%= " (latest)" if version.latest %></li>
<%- end -%>
</ul>
<%= markdown_actions %>
</main>
</body>
</html>
```
<!-- SPDX-SnippetEnd -->

## Variables

| Variable | Value |
| - | - |
| `name` | The project's name |
| `versions` | Every version of the site: trunk, unless it has [nothing to document](settings.md#which-versions-have-docs), then the releases, highest first. There is always at least one. |
| `scheme_scripts` | The paths of the scripts that give the page the color scheme that the reader chose with the button on a version's page, or else their system's |
| `style_sheets` | The paths of the style sheets that the latest version's pages link, yours last |
| `canonical_url` | The page's address under [`canonical-root`](settings.md#canonical-root), or `nil` without that setting |
| `libraries` | The path of the scripts that draw math and diagrams, for the `data-libraries` that `rdoculous.js` needs, as in the example |
| `markdown_actions` | The HTML of the "Copy as Markdown" and "View as Markdown" actions; copying needs `rdoculous.js`, as in the example |

Paths start from the site's root.

Each of `versions` has:

| Method | Value for `v1.2.3` | Value for trunk |
| - | - | - |
| `name` | `"v1.2.3"` | `"trunk"` |
| `href` | `"v1.2/index.html"` | `"trunk/index.html"` |
| `folder` | `"v1.2"` | `"trunk"` |
| `latest` | `true` for the latest version, or `false` | The same |
| `semver` | `"1.2.3"`, or `nil` when the version isn't in SemVer's form, such as `2` | `nil` |
| `gem_version` | `"1.2.3"`, as RubyGems writes it | `nil` |

## Color scheme

With the loops over `scheme_scripts` and `style_sheets`, the page follows its reader, as the versions' pages do:

| | `aliki`, the default | `folio` and `kumiko` |
| - | - | - |
| The reader pressed the button on a version's page, or on one of [another RDoculous site at the same host](settings.md#theme) | The scheme they chose | The scheme they chose |
| They didn't, and haven't been on a version's page | Their system's | Their system's |
| They didn't, and have been on a version's page | The one that the page first showed, which `aliki` stores as a choice, as with `rdoc` | Their system's |
| Scripts are off, or the browser lets a page store nothing | Their system's | Their system's |

## Rules

- **ERB doesn't escape text.** Put `ERB::Util.h(…)` around every value, as the example does, but not around `markdown_actions`, which is HTML.
- **A line from `<%-` to `-%>`** doesn't leave a blank line in the page.
- **RDoculous doesn't load your project's code or gems for the template.** Write what it needs in the template, with Ruby and its standard library.
- **RDoculous uses the template as you last committed it.**
- **RDoculous doesn't use the template when no version has docs.** [It writes a page that says so.](settings.md#which-versions-have-docs)

[An error in the template fails the build](../how-to/fix-a-build-that-stops.md#a-line-of-your-front-page-template), with the template's line:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: docs/.front-page.html.erb:1: undefined local variable or method 'nope' for main
```
<!-- SPDX-SnippetEnd -->

## The list of gems

The [`gem-index`](settings.md#gem-index) setting takes the path of a template for the list of [a repository that holds several gems](settings.md#gems). It works as the front page's does, and [the rules](#rules) are the same. This one has everything that RDoculous's list has but the links in its head:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```erb
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><%= ERB::Util.h(name) %></title>
<%- scheme_scripts.each do |path| -%>
<script src="<%= ERB::Util.h(path) %>"></script>
<%- end -%>
<%- style_sheets.each do |style_sheet| -%>
<link rel="stylesheet" href="<%= ERB::Util.h(style_sheet) %>">
<%- end -%>
<%- if canonical_url -%>
<link rel="canonical" href="<%= ERB::Util.h(canonical_url) %>">
<%- end -%>
<script src="<%= ERB::Util.h(script) %>" data-libraries="<%= ERB::Util.h(libraries) %>" defer></script>
</head>
<body class="rdoculous-front-page">
<main>
<h1><%= ERB::Util.h(name) %></h1>
<ul>
<%- gems.each do |gem| -%>
<li><a href="<%= ERB::Util.h(gem.href) %>"><%= ERB::Util.h(gem.name) %></a> <%= ERB::Util.h(gem.latest_version) %>
<p><%= ERB::Util.h(gem.summary) %></p></li>
<%- end -%>
</ul>
<%= markdown_actions %>
</main>
</body>
</html>
```
<!-- SPDX-SnippetEnd -->

| Variable | Value |
| - | - |
| `name` | The name of the list: [`name`](settings.md#name) in the settings at the root, or else the name of the root's folder |
| `gems` | Every gem that has a site, in the order of their names |
| `scheme_scripts`, `style_sheets`, `markdown_actions` | As for the front page, for the `theme` and the `style-sheet` in the settings at the root |
| `canonical_url` | The list's address under [`canonical-root`](settings.md#canonical-root), or `nil` without that setting |
| `script`, `libraries` | The paths of `rdoculous.js`, which "Copy as Markdown" needs, and of the scripts that draw math and diagrams |

Paths start from the folder of the list.

Each of `gems` has:

| Method | Value | An example |
| - | - | - |
| `name` | The gem's name | `"shop-cart"` |
| `summary` | The summary in [its gemspec](site.md#files-for-ai-agents), as the version in `latest_version` has it, or `nil` | `"Fills a cart"` |
| `latest_version` | The latest version that its site has, or `"trunk"` before the first release. It's `nil` when no version of the gem [has docs](settings.md#which-versions-have-docs), or when [`--keep-going`](command.md#--keep-going) kept a site without `rdoculous.json`, as from a script. | `"v1.2.3"` |
| `href` | The path of its site's first page, with the escapes of a URL | `"shop-cart/index.html"` |
| `folder` | The name of its site's folder | `"shop-cart"` |
