# The kumiko theme

This page is for people who change the kumiko theme. [How RDoculous builds a site](building-a-site.md#themes) says how a theme fits into a build, and what every theme of its own templates shares, traps included. This page says how kumiko's design differs, and why.

## The idea

Kumiko sets a class page as a mosaic of square, hairline-ruled modules, each headed by a tab only as wide as its label. The page is white or near-black, in neutral grays and one red.

A class page answers "what does this class have?" before "what does this member do?". So its first screen has the class's description beside its ancestors and every member, each with the first sentence of its text, and each member's row comes below. The first screen lists members by kind, whichever section of the page they are in, because a reader looks for a member by its kind first.

A guide, a source page, or a folder's index is one calm module at a reading measure.

## Why it has this shape

**A guide's module has its reading measure as its width,** and is narrower only where the window has less room. The column around the module is as wide as what is in it, so that the frame can center the column with its neighbors. Without a width, the module would be as narrow as the longest line of a short guide.

**"On this page" folds under the title on a narrow window.** A class page's markup can put the list there, and the grid moves it into the column beside the page when there is room. A guide's title is the first heading of the guide's text, which kumiko's templates can't put markup into, so a script moves the list under it, after the actions on the page's Markdown file. Without scripts, a class page's list stays where its markup puts it, and a guide's stays hidden, since only a script can fill it.

**A caution redefines the palette for its content.** It is a module of solid red, so inside it every ink is white and every fill is the red. A list's markers, a table's header, and a quotation then stay legible without a rule for each, and so does whatever content a later rule styles, as long as that rule reads the palette's colors.

**On a class page, a member's text has a measure, and its code takes the row's cell,** lists included, as in [folio](folio.md#traps). A label list is ruled as a table, so code that reached past it would cross its rules. With code, a table, or a diagram in it, the whole list takes the cell, and its text keeps the measure.

## What it doesn't do

- It has Latin fonts only. The reader's system fonts draw Japanese, Chinese, and other scripts.
