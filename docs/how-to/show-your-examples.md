<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to show your examples

Readers often want to see your library in use before they read about it. If your project has example programs, give each file a page that shows its source.

## Give the examples a section

By itself, a Ruby file gives your site [the classes in it, and no page with its source](../reference/site.md#files-that-get-pages). In `.config/rdoculous/config.kdl`, write a section that covers your examples, [with the types of files to show](../reference/settings.md#section):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
section "Examples" path="examples/**" with-files="rb,js"
```
<!-- SPDX-SnippetEnd -->

Every `.rb` and `.js` file in `examples/` now has a page with its source. The Markdown files there have pages too, so a `README.md` can introduce an example.

If your examples are in another folder, such as `demos/`, give that one.

## Keep the examples' classes out of the API reference

The classes in your examples are in the API reference, beside those of your library. If your readers never call them, add `reference=#false` to the section. The pages with the source stay:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
section "Examples" path="examples/**" with-files="rb,js" reference=#false
```
<!-- SPDX-SnippetEnd -->

## Introduce each example

The page of a Ruby file opens with the comment at the top of the file, above the source. Say there what the example does and how to run it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Takes an order from start to finish. Run it from the project's root:
#
#   ruby examples/checkout/app.rb
require "shop"

puts "Sold!"
```
<!-- SPDX-SnippetEnd -->

RDoculous does this for Ruby alone. For other languages, write the introduction in a `README.md` beside the file.

## Choose how the sidebar lists them

- **By title,** the default: `examples/checkout/app.rb` is App, in a folder called Checkout. This suits examples that stand alone.
- **As files:** add [`mode="files"`](../reference/settings.md#section), and the sidebar shows the folders and files by their real names. This suits an example app of many files, where a reader wants to see how they fit together:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```kdl
  section "Example shop" path="examples/shop/**" mode="files" with-files="rb,erb,yml"
  ```
  <!-- SPDX-SnippetEnd -->

If the title of every example ends with "Example", the section says that already. [Take the word off in the sidebar](arrange-the-sidebar.md#change-what-the-sidebar-calls-a-page):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
call (regex)#" Example$"# ""
```
<!-- SPDX-SnippetEnd -->

## Lead readers to the examples

Link to the file from your guides and your README, as you would on GitHub:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
See [a whole checkout](examples/checkout/app.rb).
```
<!-- SPDX-SnippetEnd -->

On the site, the link leads to the page with the source. In a comment in your code, [give the address of that page instead](../reference/site.md#addresses-in-a-version), from the root of the docs whatever class the comment is on:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Sells things. See {a whole checkout}[link:examples/checkout/app_rb.html].
module Shop
end
```
<!-- SPDX-SnippetEnd -->

## Keep the examples working

[RDoculous shows examples, and never runs them](../explanation/your-code.md#it-reads-and-doesnt-run). Run them in your tests, so that what readers copy works.
