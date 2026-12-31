<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How-to guides

Each guide takes you to one goal in your project. All but the first assume that you've run `rdoculous build` and looked at the site it wrote. If you haven't, [Build a docs site](../tutorials/build-a-docs-site.md) is a better place to begin.

## Get your docs online

- [How to install RDoculous](install-rdoculous.md) on your computer, or for everyone on a project and its CI, with a `Gemfile` or mise.
- [How to publish your docs](publish-your-docs.md) to GitHub Pages or another web host, each time you release. If the same docs are at two addresses, it also covers which one search engines show.
- [How to document a repository that holds several gems](document-several-gems.md), with a site for each gem and a page that lists them, on GitHub Pages or another web host.
- [How to check your docs before you publish them](check-your-docs.md), on your computer and in CI, so that a broken link doesn't hold up the docs of a release.

## Shape the site for its readers

- [How to keep files out of your docs](keep-files-out.md), such as instructions for AI agents, contributor pages, or internal classes.
- [How to arrange the sidebar](arrange-the-sidebar.md) so that readers find a page by what they came for, not by where its file is.
- [How to show your examples](show-your-examples.md) as pages, with their source code.
- [How to choose which versions readers see](choose-versions.md), and which one they see first.
- [How to make your docs look like your website](match-your-website.md), with a theme and a style sheet.
- [How to replace the front page](replace-the-front-page.md), the list of versions that RDoculous writes as `index.html`, with an ERB template of your own.

## Handle the unusual

- [How to fix a build that stops](fix-a-build-that-stops.md), including one that stops at a mistake in an old release, which you can't change.
- [How to document a project without changing its repository](document-another-repository.md).
