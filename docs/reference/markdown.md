<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Markdown

RDoculous renders Markdown files, those whose names end in `.md` or `.markdown`, as GitHub renders the files of a repository, so a page reads the same in both places. The capitals of the ending don't matter. This page lists what works, and where the site differs.

It's about those files alone. [RDoc renders the comments in your Ruby and RBS files](../explanation/markup.md#a-comment-doesnt) and your `.rdoc` files, in [RDoc's markup](https://ruby.github.io/rdoc/doc/markup_reference/rdoc_rdoc.html) or in RDoc's version of Markdown.

## What works

Everything in [GitHub Flavored Markdown](https://github.github.com/gfm/) works: tables, task lists, strikethrough, and bare addresses that become links. So do these:

| Feature | How you write it |
| - | - |
| Alerts | `> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, or `[!CAUTION]` |
| Footnotes | `Text[^1]`, and `[^1]: The note.` |
| Emoji | `:tada:` |
| Math | `$x^2$`, `$$` around a block, or a block fenced as `math` |
| Diagrams | A block fenced as `mermaid` |
| Colored code | A fence with a language, such as `ruby` or `json` |
| Videos | The address of a video attached on GitHub, `https://github.com/user-attachments/assets/…`, alone in its paragraph |
| Front matter | YAML between two lines of `---` at the start of the file, shown as a table |
| Raw HTML | The elements that GitHub keeps, such as `<details>`, `<picture>`, `<kbd>`, and `<p align="center">` |

RDoculous removes what GitHub removes from raw HTML: `<script>`, `<iframe>`, `style`, handlers such as `onclick`, and your classes and most other attributes. It removes comments too.

## Links and images

- **A relative path starts from the file's folder, and a path that starts with `/` from the repository's root,** as on GitHub. That is so for a gem in a folder too, where [the paths in the settings start from the project's root](settings.md#the-projects-root).
- **A link to a file leads to its page,** or to [a copy of the file](site.md#files-that-get-pages) when it doesn't have a page.
- **A link out of [the project's root](settings.md#the-projects-root) leads to the repository's host,** at the page's tag or commit. In the README of a gem in `gems/shop-cart`, `../../CONTRIBUTING.md` leads to that file on GitHub, GitLab.com, or Codeberg, the hosts whose addresses RDoculous knows. It finds the file or folder in your clone, without asking the host. When the commit doesn't have it, or the repository's remote is on another host, the link stops the build. This is so for links in RDoc's markup too.
- **An image from outside the project's root stops the build,** because the host's address of an image is a page about it. Copy the image into the project's root, or give its whole address.
- **Every heading has the id that GitHub gives it:** its text in lowercase, with hyphens for spaces and without other punctuation. `## Some *heading*, twice_here` is `#some-heading-twice_here`, and a second heading with the same text is `#some-heading-twice_here-1`.
- **A link or an image in raw HTML** leads where the same path in Markdown leads. `<a href="docs/guide.md#install">` leads to the page of the file, and to its heading.
- **An `id` or a `name` in raw HTML** works in a link as you wrote it, such as `#spot` for `<a name="spot"></a>`.

In the page's HTML, each of these ids starts with `user-content-`, as on GitHub. You need the prefix only in a style sheet or a script.

The ids that `rdoc` gives a heading work too. For `## Set up`, they are `set-up` and `label-Set+up`, so a link on another site to that heading, in docs that `rdoc` built, still leads there.

## The page's title

A page goes by the text of its first heading, of any level, [in the sidebar](settings.md#call) and [in `llms.txt`](site.md#files-for-ai-agents). A file without a heading goes by its name.

## Where a page differs from GitHub

- **The name of a class or method is plain text.** [RDoc turns such names into links in comments](../explanation/markup.md#a-guide-has-another-reader), and not in Markdown files.
- **A link with an id that only `rdoc` gives a heading,** such as `guide.md#label-Set+up`, works on the site. On GitHub it opens the page at its top.
- **A file with another of GitHub's endings for Markdown, such as `.mkd` or `.mdx`, isn't a Markdown file here,** and neither is a translation such as `README.md.ja`. RDoc renders it, as `rdoc` does.
- **A disabled checkbox in raw HTML shows,** where GitHub's file view removes it. It stays where you write it, and its item keeps its bullet. For a task, write `- [ ]` or `- [x]`.
- **Raw HTML can look like an alert.** `<div class="markdown-alert markdown-alert-warning">` keeps its classes, which GitHub removes.
- **Math and diagrams need JavaScript,** and [diagrams need a web server too](../how-to/check-your-docs.md#look-at-the-site-on-your-computer). Without them, a reader sees the source.
- **A diagram that asks for Mermaid's ELK layout** stays as its source.
- **An image attached on GitHub, alone in its paragraph as a bare address, shows as a video player** that plays nothing, because the address doesn't tell the two apart. Write it as an image, `![Alt text](…)`.
- **HTML that a browser could read in more than one way [stops the build](../how-to/fix-a-build-that-stops.md#has-html-that-a-browser-could-read-in-more-than-one-way),** such as a `<script>` inside an open `<frameset>`.
- **Bytes that aren't UTF-8** show as `�`.
