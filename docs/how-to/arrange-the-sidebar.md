<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to arrange the sidebar

Without settings, the sidebar has one section, Pages, which lists your files by folder in the order of their paths. That's fine for five pages. With more, sort them by what readers come for.

## Plan the sections

Write down the reasons that bring readers to your docs, the most common first. Each one is a section. A project with several kinds of docs might have "Start here", "How-to guides", "Reference", and "The project".

Then see which files belong in each. If a section's files are all in one folder, its pattern is short, and a page that you add later goes into the right section by itself. If they aren't, consider moving the files.

## Write the sections

In `.config/rdoculous/config.kdl`, write a [`section`](../reference/settings.md#section) for each, in the order in which readers should see them:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
section "Start here" path="docs/tutorials/**"
section "How-to guides" path="docs/how-to/**"
section "Reference" path="docs/reference/**"
section "The project"
```
<!-- SPDX-SnippetEnd -->

The last one has no `path`, so it lists every page that no other section covers, such as the README and the changelog. Without it, those pages are in a section called Pages.

When two patterns cover the same page, the first section gets it. So put a narrow pattern before a wide one:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
section "Upgrading" path="docs/how-to/upgrade-*.md"
section "How-to guides" path="docs/how-to/**"
```
<!-- SPDX-SnippetEnd -->

## Group pages in a long section

A `group` is a folder inside a section. You choose its pages, whatever folder they're in:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
section "How-to guides" path="docs/how-to/**" {
    group "Money" path="{refund,pay-*}.md"
}
```
<!-- SPDX-SnippetEnd -->

> [!IMPORTANT]
> [A group's pattern starts from the section's folder](../reference/settings.md#group), here `docs/how-to/`. With `path="docs/how-to/pay-*.md"`, the group would match nothing, and the build wouldn't tell you.

## Change what the sidebar calls a page

A page goes by its first heading, and a folder by its name. Often the best fix is a better heading, since readers see that on GitHub too. When you want another name in the sidebar alone, use `call`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
call "docs/how-to/README.md" "All guides"
```
<!-- SPDX-SnippetEnd -->

To change many names at once, [give a regular expression](../reference/settings.md#call). This one takes the repeated words off "How to refund an order":

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
call (regex)#"^How to "# ""
```
<!-- SPDX-SnippetEnd -->

## Change the order of the pages

Within a section or a group, pages come in the order of their paths, so `pay.md` is before `refund.md`. To put a page first, change its file's name or give it a `group`.

A file's name is [part of its page's address](../reference/site.md#addresses-in-a-version). When you rename a published page, links to it from other sites break.

## Look at the result

You don't have to commit the settings file to try it. Build, and look at the sidebar:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous build
```
<!-- SPDX-SnippetEnd -->

If a page is in the wrong section, an earlier pattern covers it. If a section is missing, it has no pages: check that [its pattern starts from the root of the repository](../reference/settings.md#patterns).
