<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# About the RDoc that builds your docs

If you've published docs with `rdoc` before, look at an old release on your RDoculous site. The words are the ones that you wrote, but the page may not look as it did then. The theme may be another one, and some code or markup may come out differently. RDoculous built that page with its RDoc, not with the RDoc of that time, and not with the one in your bundle.

That's on purpose. Every RDoculous comes with one release of RDoc, and uses it for every version of every project.

## Why not the RDoc in your bundle?

It's the first thing that a Ruby programmer would expect. Your `Gemfile.lock` pins your tools, so why not this one?

For trunk, it might work. But an old release has an old `Gemfile.lock`, and old bundles stop installing. A gem disappears, or it won't compile with today's compiler, or it needs a Ruby that you no longer have. To build the docs of ten releases, you'd keep ten bundles alive, and maybe several Rubies, for programs that nobody runs any more.

Suppose that you managed it. Each release would then have the RDoc of its day, with the bugs of its day. You'd find the same mistake on some versions and not on others, and you could never fix the old ones, because the tool that makes the mistake is part of the release.

And RDoc in your bundle is a gem among your gems. When your project needs one version of it and RDoculous another, Bundler can't give you both.

So RDoculous is an app with everything inside, Ruby included. [It reads your project as files](your-code.md#it-reads-and-doesnt-run), and never as a program. Your project can use any Ruby, and any RDoc or none, without either one noticing the other.

That's so even when [RDoculous is in your `Gemfile`](../how-to/install-rdoculous.md#in-your-projects-gemfile). The gem has the whole app in it and doesn't depend on another gem, so Bundler adds RDoculous to `Gemfile.lock`, and not the RDoc inside. If `rdoc` is there too, your project uses it, and RDoculous doesn't. Your Ruby only installs the app and starts it, which on Windows takes Ruby 3.1 or later. From then on, the app runs on the Ruby that it brought.

## Why not keep the pages that you built back then?

You may already have them. If you published docs with each release, the old pages exist, and they look just as they should.

But many projects don't have them. You might adopt RDoculous at version 20, and want docs for all twenty versions today. Nobody kept what `rdoc` wrote for version 3. The files of version 3 are still in Git, though, and RDoculous can build from those.

For the projects that did keep them, old pages have the trouble that [every kept page has](versions.md#why-every-build-makes-every-version-again): they can't show a version that came later, and no improvement ever reaches them.

## Why exactly one RDoc?

A gem that builds on RDoc would normally accept a range of its versions. RDoculous comes with one, and works with no other.

The reason is how closely the two work. To render your Markdown as GitHub does, to follow a link from a guide to a source file, or to leave out a file that can't be parsed and carry on, RDoculous replaces some of RDoc's methods with its own. RDoc never promised to keep those methods as they are. A release of RDoc that changes one could break your site in a way that nobody notices until a reader does.

With one exact version, that can't happen to you. When RDoculous moves to a later RDoc, its tests run against that RDoc first.

## What it means for you

**You choose a version of RDoculous, not of RDoc.** The RDoc comes along, and `bundle update rdoc` doesn't change your site. As long as you stay on one RDoculous, the same files give the same pages.

**An update can change every page at once,** in every version of your docs. That's the point, since it's how improvements reach old releases, and it's also a reason to [look at your site before you publish](../how-to/check-your-docs.md#look-at-the-site-on-your-computer) with a new RDoculous.

**You can't get an old look back.** If you liked how your docs looked in 2015, [a theme or a style sheet](../how-to/match-your-website.md) can come close, but the RDoc of 2015 isn't an option.

**Some old files may not make it.** Today's parsers are stricter in places than those of the past, and an old release may have a signature that they reject. [RDoculous leaves that file out](../reference/site.md#files-that-get-pages), tells you, and builds the rest.
