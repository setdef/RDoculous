<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# About what RDoculous does with your code

RDoculous reads your whole project, every release of it, and makes something that you'll probably put on the internet. It's fair to ask what it does along the way.

## It reads, and doesn't run

A docs tool could learn about a project by loading it, and then ask Ruby which classes there are. That gives good answers, and it means running the project's code, with everything that the code does as it loads. For a release from years ago, it also means installing the gems of years ago.

RDoculous only reads. It takes the files of each version from Git, and RDoc parses them as text. It never loads a file of your project, never installs a gem that your project lists, and never runs a gemspec. It does look in your gemspec for the summary, as text, so [it finds a summary that's written out](../reference/site.md#files-for-ai-agents), and not one that Ruby would have to work out.

You lose what only running code can tell: methods that your code defines as it runs have no docs unless a comment describes them. You gain that you can build docs for a project that you haven't read, or for a release that no longer runs.

There's one exception, and you have to ask for it. If you give RDoculous a template for the front page, or for the list of several gems, it runs the Ruby in that template, with all the rights that you have. So when you build the docs of a project that isn't yours, look at whether its settings have [`version-index`](../reference/settings.md#version-index) or [`gem-index`](../reference/settings.md#gem-index). Or give settings of your own with [`--config`](../reference/command.md#--config-file), and RDoculous reads them instead of the settings file in the folder that you build. If your file has [`gems`](../reference/settings.md#gems), you've asked for the settings of the project's gems too: RDoculous reads the settings file of each gem that its patterns cover, and runs the Ruby in the template that such a file has in `version-index`.

Bundler, on the other hand, does run code of the project: a `Gemfile` is Ruby, and so is a gemspec that it loads. If you start RDoculous with `bundle exec`, that happens before RDoculous starts. In a project of yours, it's what happens each time you run your tests. In a project that you haven't read, start `rdoculous` without Bundler.

## It doesn't use the network

A build doesn't send anything or fetch anything. It doesn't check links to other sites, or ask GitHub about your repository, or tell anybody that you ran it. That's why it can't warn you that a link to another site is dead, or that the commit it links to hasn't been pushed yet.

The pages are the same way. Fonts, styles, and scripts are files of your site, so a reader's browser doesn't visit another company's server to read your docs, and your docs don't break when that server does. What you put in a page is up to you: an image from another site loads from that site.

## What it could publish by accident

This is the part to think about, because RDoculous can't know which of your files are private. Consider these before you put a site on the internet:

- **Everything it builds is already in your Git history.** RDoculous leaves out files that you haven't committed. For a public repository, then, the site shows only what people can already see. For a private one, the site may be the first place where any of it is public.
- **It includes the source of your methods.** A class's page can show the code of each one.
- **It has more than your docs.** RDoc takes every text file for a page, so the site also has your `Rakefile`, your scripts, and your notes, unless [a `.document` file or the settings](../how-to/keep-files-out.md) leave them out.
- **Old releases have old files.** Something that you removed last year is still in the release before that. Leaving it out with [`exclude`](../reference/settings.md#exclude) takes it out of every version of the site, though not out of Git. Its text stays in a page or a comment that has an `:include:` of it.
- **Hiding isn't leaving out.** A page that you [`hide`](../reference/settings.md#hide) is still on the site for anyone who has its address.
- **Outside a Git repository, everything counts.** There, RDoculous can't tell what's committed, so [it reads the files in the folder as they are](../reference/site.md#outside-a-git-repository). It keeps [hidden files](../reference/site.md#hidden-files), such as `.env`, off the site unless a `.document` file, an option, or a setting has their names.

RDoculous does guard against a few accidents that you couldn't easily see. A symbolic link in your repository, or an `:include:` in a comment, can point to a file elsewhere on your computer, such as a key. RDoculous skips the first and [stops at the second](../how-to/fix-a-build-that-stops.md#includes--which-is-outside-the-versions-files). When it links to your source on GitHub, it takes the address from your Git remote, and leaves out any password that's in it.

## What your pages can do to a reader

GitHub removes scripts from Markdown files, and so does RDoculous, so a guide can't run anything in a reader's browser. In most comments, RDoc shows a script as text.

A comment that you tell RDoc to read as Markdown is different. RDoc keeps a block of raw HTML there as you wrote it, and a script in it runs on the page. If you publish docs for code that others contribute, and it has such comments, read them in a patch as carefully as the code.
