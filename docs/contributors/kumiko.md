# The kumiko theme

This page is for people who change the kumiko theme. [How RDoculous builds a site](building-a-site.md) says how a theme fits into a build, and [the folio theme](folio.md) says what every theme of its own templates shares; this page says how kumiko is put together, and why.

## The idea

Kumiko sets a class page as a mosaic of square, hairline-ruled modules, each headed by a tab: a label only as wide as its text, on the module's top edge, after a red mark 3 pixels wide. The first screen of a class page holds the class's description beside its ancestors, constants, attributes, and every method's signature with a one-line summary, so a reader sees the whole class at once. Below the mosaic, each member is one row: its signature on the left, its text on the right.

A guide, a source page, or a folder's index reads in one calm module at a reading measure, about 68 characters at 17 pixels with generous leading, between the index and "On this page". The page sits on a bright white or near-black ground, with neutral grays for fills and hairlines and one red for the tabs, the marks, the current version, links, and fills. Every module is flat and square-cornered, without a shadow.

## How the pieces fit

- **A project picks kumiko with `theme kumiko`,** as it picks folio.
- **`Theme::Kumiko` is a `Theme::Templated`.** It gives `Templated` its base name, `kumiko`, and the font each page preloads. `Templated` takes the folder, `lib/rdoculous/theme/kumiko/`, and the style sheet, `kumiko.css`, from that name, and copies the folder's fonts and the notice of the colors of code beside the style sheets, as it does for folio. Its `_head.rhtml` renders `Templated`'s head, then loads `kumiko.js`.
- **It shares the parts that would be the same in any theme.** A class page's sections, groups, and members, each method's signature, the class's description without its title heading, the ancestors, the index of classes, and the versions the bar links are values of `Templated`'s, as folio uses them. So is `Summary`, a member's text in one line, which only kumiko shows today, though nothing in it is particular to kumiko. The colors of code are `Theme::CodeColors`'s, and `theme.js` is `Templated`'s.
- **`Kumiko::Overview` is the first screen's list of members:** a class's constants, attributes, and methods of each type by visibility, from every section of its page. The mosaic lists a class's members whichever section holds them, since a reader looks for a member by its kind first, so `Overview` is kumiko's.
- **`kumiko.js` places "On this page".** Everything else that only a browser can know comes from `theme.js`.
- **The fonts are files of each version's docs,** with each font's license beside them, as folio's are.

## Why it has this shape

### The mosaic and its rows

A class page answers "what does this class have?" before "what does this member do?", so the first screen lists every member by kind, each with the first sentence of its text, beside the description. The mosaic sets the two side by side once the page's main region is at least 54rem wide, by a container query, since the index and "On this page" take a varying share of the window.

Each member's row is a grid of two cells: a signature cell of a fixed width and a text cell. The method's source opens as a row of its own under both cells, so a long line of code has the whole row. The Source toggle is the `<summary>` of a `<details>` that follows the signature in the markup, so a keyboard reaches it after the signature and before the text, as a reader sees it, and the toggle sits in the signature cell by absolute position. A `<details>` can't take part in its parent's grid in every browser, so the toggle can't be placed by the grid. Below 40rem of the members' width, the rows stack: signature, text, then source.

### The frame packs and centers

A guide's module has the width of its measure, and the frame centers the index, the module, and "On this page" as one group, so a wide window shows the module beside its neighbors, not stretched or stranded at the left. A page with no headings in its text leaves "On this page" hidden, and the frame drops that column, so the module and the index center as a pair. A class page fills the window up to 1,720 pixels, since its mosaic and rows use the width.

### "On this page" on a narrow window

"On this page" is a module that folds, a native `<details>`. Below 1,240 pixels the window has no room for it beside the page, so it sits closed under the page's title. A class page's markup puts it under the title, and the grid places it in the column beside the page on a wide window. A guide's title is the first heading of the guide's own text, which kumiko can't put markup into, so `kumiko.js` moves the disclosure under that heading on a narrow window, and back to its column when the window widens. Without the script, "On this page" stays open above the guide's module, and a guide's list is empty anyway, since `theme.js` fills it.

### The versions in the bar

The bar links the version listed first, usually trunk, the latest release, and the version being read, as a row of segments with the current one filled red, and every version, newest first, in a list under "All versions" when some aren't in the row. Two versions show as two segments; twenty show as three segments and a list, so the bar keeps its size.

### One red, and its contrast

Every text color meets 7:1 against the ground it sits on, links included. The red that fills the current version, the kind badge, a warning's head, and a caution is darker in the dark scheme, `#8f0018`, under white text at 9.6:1; in the light scheme, `#a3001b` under white is 8.2:1. Thin marks and links in the dark scheme take a lighter red, which reads on a near-black ground, where the deep red would not.

### Type

Zen Kaku Gothic New sets the interface and the prose, and Iosevka sets code and signatures, with ligatures off, since Iosevka draws `<=>` and `!=` as ligatures and Ruby's notation needs the characters.

Zen Kaku Gothic New draws some punctuation at the width of a Japanese character. Measured with fontTools 4.69.1 in the Latin file of @fontsource/zen-kaku-gothic-new 5.3.2 (checked 2026-12-16), the em dash advances 1.0 em, the ellipsis, ×, §, ¶, −, ÷, and ± 0.922 em, while ° advances 0.48 em and the curly quotes 0.24 to 0.43 em. A Latin face, Noto Sans, draws those marks through a `unicode-range`, with the degree sign, the middle dot, the dashes, and the curly quotes, so every mark in a Latin sentence takes Latin metrics. Noto Sans's Latin file holds none of U+2010 to U+2012 or U+2015, and a browser takes each of those from the next face in the stack.

### Iosevka is a subset

@fontsource/iosevka ships each weight's whole glyph set, 29,912 glyphs and about 1 MB, as its Latin file, and every version's docs carry a copy of the fonts. So kumiko carries the subset that fontTools writes of the Latin, Latin Extended, arrow, mathematical operator, box drawing, and geometric shape ranges, about 100 KB a weight. `REUSE.toml` gives the command, so a move to a newer package writes the subset again the same way.

### Graded alerts

Kumiko has one red and grays, so it grades GitHub's five alerts by form, and the severity reads before the label does: a tip in a dashed box, a note in a hairline box with a gray head, an important note under an inverted ink head, a warning under a red head inside a red border, and a caution as a module of solid red with white text, whose links and code turn white with it.

### Diagrams and tables

A Mermaid diagram keeps the size Mermaid drew it at, inside a box that scrolls, since a diagram shrunk to the column's width shrinks its text with it. Kumiko reads the width from `--rdoculous-diagram-width` and gives Mermaid its colors through `--rdoculous-diagram-*`, which `rdoculous.js` reads. A table wider than its module scrolls in the region `theme.js` wraps it in.

## Traps

- **A class page's ids are the link check's.** The test that compares a built page's ids with what RDoculous notes lists the ids that only kumiko's templates give, such as the mosaic's module headings. A new id in a template goes in that list.
- **The guide's prose rules reach anything inside the reading module,** and `kumiko.js` moves "On this page" into it on a narrow window. A rule for the prose that would also match "On this page", such as a rule for every `<details>` or every link, leaves out `.kumiko-fold` or `.kumiko-contents`.
- **Kumiko's partials share one binding per page,** as folio's do. Kumiko's locals start with `kumiko_`.
- **`light-dark()` resolves where a color is computed.** A caution sets its colors from the tokens on itself, not by inheriting them.
- **Mermaid's inline `max-width` beats any style sheet's** without `!important`, which is why kumiko's rule for a diagram's picture has it.

## What it doesn't do

- It carries Latin faces only. A page in Japanese, Chinese, or another script draws those characters from the reader's system fonts.
- It colors `ruby-value` symbols as numbers, since RDoc doesn't tell the two apart.
- It finds only a run's classes, modules, constants, and methods in the search, as Aliki does.
