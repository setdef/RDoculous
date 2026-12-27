<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to keep files out of your docs

Your site has docs of [every file that `rdoc` would document](../reference/site.md#files-that-get-pages): the classes in your Ruby and C files, a page for each Markdown file, and a page for each other text file, such as `LICENSE` or `Rakefile`, in every folder but `test` and `spec`. Some of those aren't for your readers: code of other projects, tools, instructions for AI agents, notes for contributors, drafts, or the insides of your library.

Everything here goes in `.config/rdoculous/config.kdl`, except a `.document` file and `:nodoc:`.

## Choose between a `.document` file and settings

| | [`.document`](../reference/site.md#choose-the-files-yourself) | [`exclude`](../reference/settings.md#exclude) |
| - | - | - |
| You list | What has docs | What doesn't |
| It counts | From the first release that has the file | In every version, old releases too |
| `rdoc` reads it too | Yes | No |

When most of your repository isn't for readers, save a `.document` at [the project's root](../reference/settings.md#the-projects-root), with the files and folders that are:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
*.md
docs
lib
sig
```
<!-- SPDX-SnippetEnd -->

Commit it, and trunk has docs of these alone. Your releases don't have the file, so `exclude` what you don't want in their docs:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
exclude "Gemfile*" "LICENSE" "Rakefile" "bin" "ext" "vendor" "web"
```
<!-- SPDX-SnippetEnd -->

Start with code of other projects, such as in `vendor/`, since that can be most of a repository. In a gem whose old releases each have about 120 such files, a site of 14 releases has 2,763 pages and takes 59 seconds to build. With `exclude` for them and the project's tools, it has 691 pages and takes 29 seconds.

## Decide between leaving out and hiding

| | [`exclude`](../reference/settings.md#exclude) | [`hide`](../reference/settings.md#hide) |
| - | - | - |
| The file's page | Isn't on the site | Is on the site, at its usual address |
| The sidebar | Doesn't list it | Doesn't list it |
| A link to it from another page | Fails the build | Works |
| Good for | Files that aren't for readers, such as `AGENTS.md` | Pages that a few readers need, such as `CONTRIBUTING.md` |

If your README links to the file, `hide` it. If nothing does, `exclude` it.

## Leave files out

[Give the paths from the project's root](../reference/settings.md#patterns). A folder covers everything in it.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
exclude "AGENTS.md" "CLAUDE.md" "docs/drafts"
```
<!-- SPDX-SnippetEnd -->

If the build now stops at a link that leads nowhere, [a page links to a file that you left out](fix-a-build-that-stops.md#links-to--which-leads-nowhere). Take out the link, or `hide` the file instead.

A page or a comment that has an `:include:` of the file still shows its text. Take out the `:include:`, or `exclude` the file that has it too.

## Hide pages

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
hide "CONTRIBUTING.md" "docs/contributors"
```
<!-- SPDX-SnippetEnd -->

This tidies the sidebar, and keeps nothing secret: anyone with the address can read the page, and [the index of its folder](../reference/site.md#addresses-in-a-version) lists it.

## Leave out internal classes

To leave out all the classes that a folder defines, exclude the folder. RDoc leaves out folders called `test` and `spec` by itself. If you have signatures, exclude their folder too, or the classes keep pages made from the signatures:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
exclude "lib/shop/internal" "sig/shop/internal"
```
<!-- SPDX-SnippetEnd -->

When your project is an app that nobody calls from Ruby, leave out the whole API reference, with every folder that has code:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
exclude "app" "exe" "lib" "sig"
```
<!-- SPDX-SnippetEnd -->

To keep a page of each file and leave out only the classes, give the folder a section [with `reference=#false`](../reference/settings.md#section):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
section "Inside Shop" path="{lib,sig}/shop/internal/**" with-files="rb,rbs" reference=#false
```
<!-- SPDX-SnippetEnd -->

### Leave out one class

If nothing else is in the class's files, exclude them, as with a folder: `exclude "lib/shop/hidden.rb" "sig/shop/hidden.rbs"`.

If the class shares a file with code that your readers need, mark it with RDoc's `:nodoc:`, on the same line as its name, not above it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
class Shop::Hidden # :nodoc:
end
```
<!-- SPDX-SnippetEnd -->

The site has what RDoc shows, and RDoc still shows a marked class in these cases:

| Case | What the site still has | How to leave it out |
| - | - | - |
| Another `.rb` file adds to the class | The class, with what that file adds | Mark the class in that file too |
| A signature in `sig/` declares a method of the class, or has a comment on the class | The class, with what the signature says | Put the class's signature in a file of its own, and exclude that file |
| Another class is inside the marked one | Both classes, the marked one without its methods | Mark the outer class with `:nodoc: all` |
| The inner class is defined outside the outer one's body, as in another `.rb` file | Both classes, the marked one without its methods | Mark the inner class there too |

You can't mark a class in its signature: RDoc doesn't act on `:nodoc:` there, and shows it as text.

`private_constant` leaves out a constant that has a value, such as `LIMIT = 10`, but not a class. Mark the class with `:nodoc:` too.

All of this holds for modules as well. A build doesn't say when a marked class still has a page, so [look for the class on the site](check-your-docs.md#look-at-the-site-on-your-computer) before you publish.

### Leave out one method

Mark the method the same way:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
def recount # :nodoc:
end
```
<!-- SPDX-SnippetEnd -->

If a signature declares the method, the site still has it. A class's signature can be in several files, so declare the method in one that you exclude.

RDoc doesn't show methods that are `private` in Ruby, so you don't have to mark those, unless [your RDoc options](../reference/rdoc-options.md) have `visibility: :private`.

## Old releases

[One settings file is for every version](../reference/settings.md#how-rdoculous-reads-the-file), so a file that you leave out today is gone from the docs of old releases too. A `:nodoc:` isn't: it counts from the release that has it in its code. You can't change the code of a tagged release, so the only way to leave out a class that it shows is to exclude the class's files, with everything else in them.
