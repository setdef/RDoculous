<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# About Markdown and RDoc markup

On an RDoculous site, two kinds of text live side by side. Your guides look as they do on GitHub. The comments in your code look as RDoc shows them. Write `Shop::Cart` in a comment, and it becomes a link to the class. Write it in a guide, and it stays plain text. That seems inconsistent until you ask where else each text is read.

## A guide has another reader

People read your README on GitHub before they ever see your docs site. You read it there too, to check how it looks. So GitHub has already settled what a `.md` or `.markdown` file in your repository means: what a table looks like, which HTML is allowed, what `> [!NOTE]` does, [which address a heading has](../reference/markdown.md#links-and-images).

RDoc has a Markdown of its own, and it's older than much of this. It's a different dialect. Given a README that uses GitHub's features, it shows some of them as text, and gives headings other addresses, so links that work on GitHub break. You'd have to write for both, and look at both each time.

RDoculous takes GitHub's side instead. If a page is right on GitHub, it's right on your site, and you don't have to learn anything about RDoculous to write a guide.

It follows that some things you might like are missing. The clearest is the one above: a class's name in a guide doesn't become a link. RDoc could do that, but GitHub doesn't, and a name that's a link in one place and not in the other is a difference that you'd have to remember.

## A comment doesn't

GitHub never renders the comments in your code. It shows them as code. The place where they turn into a page has always been RDoc, for as long as Ruby has had docs. So for comments, RDoc is the authority, and it would be odd to overrule it.

There's a lot to keep. RDoc's markup has directives such as `:call-seq:` and [`:nodoc:`](../how-to/keep-files-out.md#leave-out-one-class), links to methods, and lists of labels, and comments all over the Ruby world are written with them. The same comments are read by `ri` in a terminal, and by an editor that shows a method's docs. If RDoculous read them in its own way, they'd be right on your site and wrong everywhere else.

`.rdoc` files go with the comments. GitHub renders those too, but it uses RDoc to do it, so here the two authorities agree.

## Where the line falls

The rule, then, is that RDoculous shows each text as the place that you wrote it for would. For almost every file, it's clear which place that is.

Comments written in Markdown are the exception. Many projects tell RDoc to read their comments as Markdown, and such a comment is in RDoc's Markdown, not GitHub's. A `<details>` that works in your README shows as text there. It's the one spot where you have to remember which side of the line you're on, and a reason to keep comments plain, and to put the long explanation in a guide.
