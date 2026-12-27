<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to choose which versions readers see

Without settings, your site has trunk and [the highest release of each minor version](../explanation/versions.md#why-a-minor-version-and-not-each-release), and it opens with a list of them. Change that when the list is long, when old releases aren't worth reading about, or when most readers want only the latest.

## Start from how your project changes

| Your project | Settings |
| - | - |
| Is a library with [semantic versioning](https://semver.org/) | None: a patch release rarely changes the docs, so one set for each minor version is enough |
| Has many minor versions, and people upgrade within a major version | [`versions "major"`](../reference/settings.md#versions) |
| Changes its API in patch releases | `versions "patch"` |
| Is an app that people always update | `versions "latest"`, or `"latest-and-trunk"` if they also try unreleased code |
| Has no releases, or makes them without tags | `versions "trunk"` |

These go in `.config/rdoculous/config.kdl`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
versions "major"
```
<!-- SPDX-SnippetEnd -->

RDoculous finds your releases by their Git tags: `v`, then a version, such as `v1.2.0`. If your tags have another form, such as `release-1.2.0` or `shop-cart/v1.2.0`, give it in [the `tags` setting](../reference/settings.md#tags).

## Drop old releases

Keep the docs of a release as long as people use it. To start from a version, name it without the `v`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
oldest-version "1.0.0"
```
<!-- SPDX-SnippetEnd -->

This also helps when [an old release has a broken link that stops your build](fix-a-build-that-stops.md#when-the-link-is-in-an-old-release).

## Choose what readers see first

- **[The list of versions,](replace-the-front-page.md)** the default. It suits a site that people reach from links to a version.
- **The latest release,** with [`root "latest"`](../reference/settings.md#root). Readers arrive at your README, and switch versions from there. It suits a site that people reach from your repository or a search engine.
- **Trunk,** with `root "trunk"`. It suits a project whose readers follow its development.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
root "latest"
```
<!-- SPDX-SnippetEnd -->

## Link to the docs from elsewhere

From your README, your website, and your gem's `documentation_uri`, link to [an address that outlives a release](../explanation/versions.md#trunk-and-latest):

- With the list of versions or trunk at the root, link into `latest/`, such as `https://example.com/docs/latest/`.
- With `root "latest"`, link to the root.

Link to a version's folder, such as `v1.2/`, only when you mean that version.

## Before you change a published site

`versions` and `root` change the addresses of pages, and links from other sites break. Choose early if you can.

[A build doesn't delete the folders of versions that you drop](../reference/site.md#the-output-folder). If you build into the same folder each time, delete it first. [RDoculous's workflow for GitHub Pages](publish-your-docs.md#to-github-pages) always starts from nothing.
