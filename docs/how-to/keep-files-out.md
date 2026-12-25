# How to keep files out of your docs

[RDoculous gives a page to every Markdown and RDoc file](../reference/site.md#files-that-get-pages) at the root of your repository and in `doc/` and `docs/`, and to every class in `lib/` and `sig/`. Some of those aren't for your readers: instructions for AI agents, notes for contributors, drafts, or the insides of your library.

Everything here goes in `.config/rdoculous/config.kdl`, except the last section.

## Decide between leaving out and hiding

| | [`exclude`](../reference/settings.md#exclude) | [`hide`](../reference/settings.md#hide) |
| - | - | - |
| The file's page | Isn't on the site | Is on the site, at its usual address |
| The sidebar | Doesn't list it | Doesn't list it |
| A link to it from another page | Fails the build | Works |
| Good for | Files that aren't for readers, such as `AGENTS.md` | Pages that a few readers need, such as `CONTRIBUTING.md` |

If your README links to the file, `hide` it. If nothing does, `exclude` it.

## Leave files out

[Give the paths from the root of the repository](../reference/settings.md#patterns). A folder covers everything in it.

```kdl
exclude "AGENTS.md" "CLAUDE.md" "docs/drafts"
```

If the build now stops at a link that leads nowhere, [a page links to a file that you left out](fix-a-build-that-stops.md#links-to--which-leads-nowhere). Take out the link, or `hide` the file instead.

## Hide pages

```kdl
hide "CONTRIBUTING.md" "docs/contributors"
```

This tidies the sidebar, and keeps nothing secret: anyone with the address can read the page, and [the index of its folder](../reference/site.md#addresses-in-a-version) lists it.

## Leave out internal classes

To leave out all the classes that a folder defines, exclude the folder:

```kdl
exclude "lib/shop/internal"
```

When your project is an app that nobody calls from Ruby, leave out the whole API reference:

```kdl
exclude "lib" "sig"
```

To leave out one class or method, mark it in the code with RDoc's `:nodoc:`, on the same line as its name:

```ruby
class Shop::Hidden # :nodoc:
end
```

RDoc doesn't show methods that are `private` in Ruby, so you don't have to mark those.

## Old releases

[One settings file is for every version](../reference/settings.md#how-rdoculous-reads-the-file), so a file that you leave out today is gone from the docs of old releases too. A `:nodoc:` isn't: it counts from the release that has it in its code.
