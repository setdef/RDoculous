# The folio theme

This page is for people who change the folio theme. [How RDoculous builds a site](building-a-site.md#themes) says how a theme fits into a build, and what every theme of its own templates shares, traps included. This page says how folio's design differs, and why.

## The idea

Folio sets each page as a sheet of a standards manual: a running head, margins that hold what helps the reader move around, and one reading column. It has one ink on one paper, and rules, not colors, open and part the blocks.

- **The one tint means "you are here",** and nothing else: the current version, page, and section. So a link in running text has a separate color and a full underline, and alerts, which GitHub tells apart by color, are told apart by weight, from a note between two rules to a caution inverted whole.
- **A class page reads as a dictionary.** Each member's Ruby notation, such as `::new`, `#brew`, or `::MAX_CAPACITY`, sits flush left in a gutter, and the member's signature and text follow it. The notation is Ruby's, so a reader who knows Ruby reads it without a legend.

## What stays in view

The actions on a page's Markdown file and "On this page" stay in view as the reader scrolls, and everything else in their margin scrolls away behind them: a class's ancestors on a wide window, and the index on a guide between 761 and 1179 pixels, where both are in the left margin. A long "On this page" scrolls in itself. On those guides it leaves 12rem of the window to the index, which a reader could otherwise never reach.

## Traps

- **A list keeps the measure, and the code, tables, and diagrams in its items reach past it** by the room that it leaves, with a negative margin. Text directly in an item has no element of its own to limit, so the limit stays on the list. The room is a length registered with `@property`, so that the browser computes it in the list's font: a plain custom property would measure its `ch` again in the monospace face of the code. The room is measured from a query container, which keeps its children's margins inside it, so only a grid item or an element with padding can be one without moving anything.
- **What stays in view hides what a keyboard reaches behind it,** so `theme.js` scrolls a focused link out. A `scroll-margin-top` alone doesn't do that in Firefox, which leaves a covered link where it is (checked 2026-12-24 with Firefox 162).
- **The end of a class page pushes "On this page" up,** behind the actions if it is as tall as the window. So a long one ends above the bottom of the window by the height of the colophon, which `--folio-foot` repeats.
- **A caution takes the opposite color scheme.** `light-dark()` resolves where a color is computed, so the caution's rule sets its color and ground again from the palette. Without that, it keeps the colors its parent computed.

## What it doesn't do

- Folio doesn't number the lines of a source file's listing.
