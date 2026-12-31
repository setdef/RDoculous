<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# About moving from `rdoc`

If you build your docs with `rdoc` today, you can run `rdoculous build` in the same project, and your comments mean what they always have. RDoc is inside RDoculous. It reads your code, its directives, and [your `.rdoc_options`](../reference/rdoc-options.md), and it writes your pages in its default theme. RDoculous adds to those pages, with a switcher between versions, for example, and a Markdown copy of each page for AI agents. If your `Gemfile` has `rdoc`, it can stay there or go: [RDoculous doesn't use it](which-rdoc.md#why-not-the-rdoc-in-your-bundle).

Some things are different all the same. Each of these has a reason, and you may want to know them before you switch.

Which files get docs isn't one of them. RDoculous documents [the files that `rdoc` would](../reference/site.md#files-that-get-pages) in a checkout of each version, and your `.document` files and the `exclude` in your `.rdoc_options` apply. If you give `rdoc` the files on its command line, as in `rdoc lib README.md`, [list them in a `.document`](../how-to/keep-files-out.md#choose-between-a-document-file-and-settings) instead.

## Your docs have versions

`rdoc` documents the files in front of it. RDoculous documents your project as it is and as each release left it, side by side, and [that's its main idea](versions.md). Two things follow.

**It reads what you've committed.** A release is only in Git, not on your disk, and RDoculous reads your latest commit in the same way. So a comment that you've just edited isn't on the site until you commit it. Without Git, [it reads the folder as it is](../reference/site.md#outside-a-git-repository), as `rdoc` does.

**An address starts with the version.** `rdoc` writes the page of `Shop::Cart` at `Shop/Cart.html`. RDoculous writes it at `trunk/Shop/Cart.html`, `v1.2/Shop/Cart.html`, and so on. If other sites link to the docs that you have online, those links would break. The setting [`root "trunk"`](../reference/settings.md#root) keeps them working: the docs of your latest commit are then at the top of the site, where `rdoc` has them, and the releases are in folders beside them.

## The first page is your README

Unless you name a main page, `rdoc` opens your docs with one sentence, such as "This is the API documentation for Shop." That tells someone who has just arrived very little, so RDoculous opens them with your README, also when your `.document` doesn't list it.

The sidebar has the same reader in mind. RDoc lists a page by its file's name. RDoculous lists it by its first heading, because people look for "How to install Shop" and not for `install`. The README is in the list as well. Folders are inside folders, as in your project, with their names in words. The list stays open on a class's page, where RDoc closes it, so that readers of the reference see that there are guides.

## Your guides look as they do on GitHub

RDoc has a Markdown of its own, and shows your `.md` and `.markdown` files in it. RDoculous shows them as GitHub does, because that's where you and your readers see them first. [Markdown and RDoc markup](markup.md) has the whole story. In short, a guide gains alerts, footnotes, math, and diagrams, and loses what only RDoc's Markdown has, such as a link on the name of a class. Your comments and your `.rdoc` files stay RDoc's.

## A broken link stops the build

RDoc doesn't check your links and images. RDoculous does, and when a link leads nowhere or an image isn't there, it stops before it changes your site. Docs are often built by a machine after a release, when nobody is looking at them, so a reader would be the first to find the mistake.

RDoc also makes links of some text that you never meant as one, such as `row[i]`. Your site has them, as with `rdoc`, and the build passes over them. You can [keep RDoc from linking them](../how-to/fix-a-build-that-stops.md#when-the-build-works-but-the-site-is-wrong). To turn off the check of the other links, use [`check-links #false`](../reference/settings.md#check-links).

`rdoc` writes some broken links itself. When a file's name has a `?` or a `#`, the links to its page in the sidebar and from an `rdoc-ref:` lead nowhere, and so does the page's canonical address, because a browser takes the character for the end of the path. On your site, each of them has an escape in place of the character, and leads to the page.

## Files from elsewhere stay out

An `:include:` can have the path of any file on your computer, and a symbolic link in your project can lead to one. `rdoc` follows both. RDoculous builds releases that you may not have looked at in years, for a site on the internet, and a private key shouldn't end up there. So [it skips the symbolic links and stops at the `:include:`](your-code.md#what-it-could-publish-by-accident). Outside a Git repository, it also skips a symbolic link to a hidden file of your project, such as `.env`, because such a file can be private.

## The choice of themes is short

A site has RDoc's default theme, Aliki, or one of RDoculous's, [folio and kumiko](../reference/settings.md#theme). It can't have Darkfish, which RDoc says it will remove in version 9, or a theme from a gem of yours, because [RDoculous is an app that never loads your gems](which-rdoc.md#why-not-the-rdoc-in-your-bundle). It writes a website and nothing else, so keep `rdoc --ri` for the docs that `ri` shows. Pages are in UTF-8, with RDoc's words in English.

In Aliki, RDoculous repairs three places where a reader can't read something. A project's name that is too long for one line wraps, where it would run under the search box. An image or a video that is wider than the text shrinks to fit. The button that copies a block of code is beside the code, not over it. The rest of RDoc's design is as RDoc made it.

A press of Aliki's button for light or dark also counts on [every other site at the same host that RDoculous built](../reference/settings.md#theme), whatever its theme. So a reader who chose the dark form on one gem's site doesn't get a light page on the next.

## Options are in files

[The options of `rdoculous build`](../reference/command.md#rdoculous-build) say where the site goes, which [settings](../reference/settings.md) count, and how to build several gems. It has none of `rdoc`'s, because each version of your docs has its own: RDoculous takes them from the `.rdoc_options` of that version, and [from the environment variable `RDOCOPT`](../reference/rdoc-options.md#options-in-rdocopt) for all versions. If you give `rdoc` options in a Rake task or a script, `rdoc --write-options` with the same ones writes the file.

## A folder in a repository isn't a project by itself

`rdoc` documents the folder that you run it in. RDoculous looks for your project from there up: the nearest folder with a settings file, or else the whole repository, so that you can build your docs from any folder of it. In a repository that holds several gems, [each gem can have a site](../how-to/document-several-gems.md).
