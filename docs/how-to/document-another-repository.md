<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to document a project without changing its repository

You can build a site for a project whose repository you can't change, or don't want to: a dependency without a docs site, say, or a library whose docs you host for your team. The settings stay in a repository of yours.

If you'll put the site where others can read it, check first that the project's license lets you.

## Set it up

1. Clone the project beside your repository, with its whole history, so that [RDoculous finds its releases](choose-versions.md):

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git clone https://github.com/example/shop.git
   ```
   <!-- SPDX-SnippetEnd -->

2. In your repository, write the settings, for example in `docs-sites/shop.kdl`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```kdl
   name "Shop"
   exclude "AGENTS.md"
   ```
   <!-- SPDX-SnippetEnd -->

   Write every path in the file as you would in the project's own settings: [from the project's root](../reference/settings.md#the-projects-root), not from your repository's.

3. Build from the project's folder, with your file:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   cd shop
   rdoculous build --config ../my-site/docs-sites/shop.kdl --output ../my-site/public/shop
   ```
   <!-- SPDX-SnippetEnd -->

Install RDoculous [with `gem install`](install-rdoculous.md#with-gem-install) or from an archive for this, and don't write `bundle exec` before it. In this folder, [Bundler would run the project's `Gemfile`](../explanation/your-code.md#it-reads-and-doesnt-run), which probably doesn't have RDoculous.

If the project has a `.config/rdoculous/config.kdl`, RDoculous ignores it when you give [`--config`](../reference/command.md#--config-file). Copy from it what you need.

For one gem of a repository that holds several, save an empty `.config/rdoculous/config.kdl` in the gem's folder of your clone, and build from there. RDoculous then takes [that folder as the project's root](../reference/settings.md#the-projects-root), and your settings from the file that you give. You don't have to commit the empty file. In your settings, give [the form of the gem's tags](../reference/settings.md#tags).

## Keep it up to date

Fetch the project's changes and its new tags, then build again:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git pull --tags
rdoculous build --config ../my-site/docs-sites/shop.kdl --output ../my-site/public/shop
```
<!-- SPDX-SnippetEnd -->

## What you can't set from outside

[`style-sheet`](../reference/settings.md#style-sheet) and [`version-index`](../reference/settings.md#version-index) take files that are committed in the project itself. Without changing the project, [choose among RDoculous's themes](match-your-website.md#choose-a-theme), and use its front page or [`root "latest"`](../reference/settings.md#root).

[You can't mend the project's broken links and images either](fix-a-build-that-stops.md#when-the-link-is-in-an-old-release). When one stops the build, [`exclude`](../reference/settings.md#exclude) the page that has it, or turn the check off with `check-links #false`.
