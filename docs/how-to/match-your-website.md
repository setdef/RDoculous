<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to make your docs look like your website

[Choose the theme](../reference/settings.md#theme) that is nearest to what you want, then change its colors and details with a style sheet of yours. All of this goes in `.config/rdoculous/config.kdl`.

To change the page at the root of the site, which lists the versions, see [How to replace the front page](replace-the-front-page.md).

## Choose a theme

Build your site once with each, and compare the same page: a guide if your readers mostly read guides, or a class if they look up methods.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
theme "folio"
```
<!-- SPDX-SnippetEnd -->

| Theme | A guide | A class |
| - | - | - |
| `aliki`, the default | RDoc's own look, with the sidebar on the left | Each method in turn, with its source under a button |
| `folio` | One column of text, with the index in the margin | Set like a dictionary, with `::new` or `#add` beside each entry |
| `kumiko` | One column of text, in grays and one red | Opens with every signature at a glance, then an entry for each |

Your style sheet depends on the theme, so choose the theme first.

## Add a style sheet

1. Save a CSS file in your project, such as `docs/site.css`.
2. Give its path from [the project's root](../reference/settings.md#the-projects-root):

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```kdl
   style-sheet "docs/site.css"
   ```
   <!-- SPDX-SnippetEnd -->

3. Commit both, and build. Commit again after each change to the CSS: [RDoculous uses the file as it is in your last commit](../reference/settings.md#how-rdoculous-reads-the-file).

[Every page of every version has your style sheet](../reference/settings.md#style-sheet), old releases included, and it comes after the theme's, so your rules win over the theme's where both are as specific.

## Use your color

Each theme keeps its accent color in a CSS variable. Give it a color for the light scheme and one for the dark. For folio:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```css
:root {
  --folio-tint: light-dark(#9d174d, #f9a8d4);
}
```
<!-- SPDX-SnippetEnd -->

For kumiko, the variable is `--kumiko-red`. For aliki, set the two schemes apart:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```css
:root {
  --color-accent-primary: #9d174d;
}

[data-theme="dark"] {
  --color-accent-primary: #f9a8d4;
}
```
<!-- SPDX-SnippetEnd -->

Look at the result in both schemes. The themes' colors have enough contrast to read easily, and yours need it too.

## Change something else

Open a page in your browser's developer tools, find the element, and write a rule for the class or variable that you see there. To style the front page alone, start the selector with `body.rdoculous-front-page`.

> [!WARNING]
> The names of the themes' classes and variables can change with any release of RDoculous. [After you update it](../explanation/which-rdoc.md#what-it-means-for-you), look at your site before you publish.

A style sheet can use images and fonts at a whole address, such as `https://example.com/logo.svg`. RDoculous doesn't copy files that only your style sheet uses.
