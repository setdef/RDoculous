<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# About docs for every version

Most docs sites describe one thing: the latest release, or whatever was on the main branch when somebody last published. RDoculous builds docs for your releases side by side, and builds all of them again each time. Both choices have a price, so here is what they buy.

## What a release does to your docs

Suppose that your site has one set of docs, and you release 2.0. Until you publish the docs again, they're too old for the people who upgraded. Once you do, they're too new for everyone who didn't. Someone who runs 1.4 looks up a method and finds one that they don't have, or one that works differently now. Their code hasn't changed, and yesterday the docs were right.

Publishing sooner shortens the first problem and starts the second one earlier. So the more often you release, the more people your docs fail, and if you care about those people, that's a reason to release less.

Docs for each version take that reason away. A release adds docs to the site and leaves the others as they were, so the person on 1.4 can switch to 1.4, and read what was true when you released it.

A note such as "since 2.3" helps with a method that was added. It doesn't help with one that you removed, renamed, or changed, unless you keep every note forever. Docs built from the release's files don't need notes: they say what was true, because they are what you wrote then.

It frees you, too. If each version has its docs, you can change trunk's docs as boldly as trunk's code, and release as often as you like.

## Why a minor version, and not each release

By default, `v1.2/` has the docs of the highest 1.2 release. Under [semantic versioning](https://semver.org/), a patch release fixes things and doesn't change how you call them. So the docs of 1.2.4 suit a reader who has 1.2.1, and probably say it better. A folder for each patch would give readers a long list to choose from, where most of the choices don't matter.

Not every project works that way, which is why [there's a setting](../reference/settings.md#versions). The default is a bet that yours does.

## Trunk and latest

Two names in the site aren't versions that anyone can install by number.

**Trunk** is the commit that you built from. It documents code that nobody has released, for the people who help to make it, or who wait for a fix. RDoculous always calls it trunk, whatever your branch is called, because the word has to mean the same on every site.

**Latest** is the highest release that isn't a prerelease, which is the one that `gem install` would choose. Its docs are in the site twice: in the folder of their version, and in `latest/`. The second copy is there for links. A link from your README to `v1.2/` is out of date after the next release, and one to `latest/` never is.

RDoculous could have made `latest/` a redirect instead. But then a link to a page inside it, such as `latest/Cart.html`, would need a redirect too, and so would every other page. A copy needs nothing from the web server.

## Why every build makes every version again

A release never changes, so building its docs once ought to be enough. It would be, if the pages held nothing but the release.

They hold more. Each page lists the other versions, so a new release changes every page that came before it. And [each page is made by RDoculous](which-rdoc.md), whose own changes should reach old pages as well: a fix for a badly rendered table, a theme that's easier to read, a correction for people who use a screen reader. If old pages were kept as they were first built, your site would become a museum of every RDoculous you ever ran, with each version of your docs looking and behaving a little differently.

There's also the question of where to keep them. Old pages would need a home that survives from one build to the next, and a build in CI starts from an empty computer. What RDoculous needs is what Git already keeps: the files of each release. From those, any computer can make the whole site.

The price is time, and it grows with your releases. It's lower than it sounds: a site of about 4,300 pages takes about a minute. When that's too long, `versions` and [`oldest-version`](../reference/settings.md#oldest-version) cut the list, and the question to ask is the reader's: does anyone still use this release?

The other price is that [an old release can stop a build today](../how-to/fix-a-build-that-stops.md#when-the-link-is-in-an-old-release). Its broken link or image was always broken, but you can't go back and fix it. What to do about it is your choice: leave out the page, leave out the release, or turn the check off.
