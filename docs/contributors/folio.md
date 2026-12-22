# The folio theme

This page is for people who change the folio theme. [How RDoculous builds a site](building-a-site.md#themes) says how a theme fits into a build, and what every theme of its own templates shares, traps included. This page says how folio's design differs, and why.

## The idea

Folio sets each page as a sheet of a standards manual: a running head, margins that hold what helps the reader move around, and one reading column. It has one ink on one paper, and rules, not colors, open and part the blocks.

- **The one tint means "you are here",** and nothing else: the current version, page, and section. So a link in running text has a separate color and a full underline, and alerts, which GitHub tells apart by color, are told apart by weight, from a note between two rules to a caution inverted whole.
- **A class page reads as a dictionary.** Each member's Ruby notation, such as `::new`, `#brew`, or `::MAX_CAPACITY`, sits flush left in a gutter, and the member's signature and text follow it. The notation is Ruby's, so a reader who knows Ruby reads it without a legend.

## Traps

- **A caution takes the opposite color scheme.** `light-dark()` resolves where a color is computed, so the caution's rule sets its color and ground again from the palette. Without that, it keeps the colors its parent computed.

## What it doesn't do

- Folio doesn't number the lines of a source file's listing.
