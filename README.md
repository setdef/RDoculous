# RDoculous

RDoculous builds a Ruby project's docs site with RDoc: the docs of trunk, and of every released minor version, each from that version's files. It reads each release from git and never installs its bundle or runs its code, so one run of RDoculous builds every version with the same RDoc, even versions whose bundles no longer install.

## Requirements

- git, on your `PATH`.
- A project in a git repository, whose releases are tags named `vMAJOR.MINOR.PATCH`, such as `v1.2.3`.

RDoculous is a [Fledge](https://github.com/setdef/Fledge) app: it carries its own Ruby and its own RDoc, and ignores the Ruby, the bundle, and the version of RDoc that your project uses.

## Build a site

In your project's folder, run:

```console
$ rdoculous build
rdoculous: building trunk
rdoculous: building v1.2.1
rdoculous: building v1.1.0
rdoculous: wrote the site to /home/you/shop/tmp/site
```

RDoculous wrote the site into `tmp/site`, where Bundler's `bundle gem` template has Git ignore it. To build it somewhere else, pass `--output`:

```console
$ rdoculous build --output public
```

## Settings

RDoculous reads your project's settings from `.config/rdoculous/config.kdl` in its repository, a [KDL](https://kdl.dev) file. Commit it, so that every maintainer, and CI, builds the same site. Without the file, RDoculous builds with its defaults. The settings in the checkout you build from apply to every version, releases included, so a release made before the file existed needs none.

```kdl
name "The Shop"
check-links #true
```

| Setting | Value | Without it |
| --- | --- | --- |
| `name` | A string: your project's name, for every page's title and the site's `index.html`. | The name of the repository's folder. |
| `check-links` | `#true` to fail the build on a link that leads nowhere, as [Checking links](#checking-links) describes. | RDoculous leaves links unchecked. |

Each release of RDoculous comes with `rdoculous.schema.kdl`, the file's [KDL Schema](https://github.com/kdl-org/kdl/blob/main/SCHEMA-SPEC.md). Before it builds, RDoculous checks your settings file against that schema, and when they don't match, it stops and prints the line of each fault:

```console
$ rdoculous build
rdoculous: .config/rdoculous/config.kdl:2: check-links takes a boolean, not yes
```

KDL 2 writes a boolean as `#true` or `#false`, so `check-links yes` and `check-links true` are both faults.

### Checking links

With `check-links #true`, RDoculous reads every page of every version once it has built them all, before it puts the site in the output folder. When a link leads to no page or file of the site, or to a heading or anchor that its page lacks, RDoculous stops, prints each such link with the page it's on, and leaves the output folder as it was:

```console
$ rdoculous build
rdoculous: building trunk
rdoculous: building v1.0.0
rdoculous: trunk/README_md.html links to doc/gide_md.html, which leads nowhere
rdoculous: trunk/README_md.html links to doc/guide_md.html#instal, which leads nowhere
rdoculous: trunk/index.html links to doc/gide_md.html, which leads nowhere
rdoculous: trunk/index.html links to doc/guide_md.html#instal, which leads nowhere
```

Each page is named by its path in the site, and each link by the address on the page, so the README's link to `doc/gide.md` shows as `doc/gide_md.html`. The README is both `index.html` and `README_md.html`, so RDoculous reports each of its links twice. RDoculous checks the links in a page's text, in its HTML blocks, and in the theme around it, but not inside an HTML comment, a `<script>`, or a `<style>`. It skips a link with a scheme, such as `https://ruby-doc.org` or `mailto:`, and a link from the root of the server, such as `/about`, so it never reaches the web. A link that leads out of the site's folder, such as `../../blog/`, leads nowhere in the site, so RDoculous reports it.

> [!WARNING]
> RDoculous checks every version, and builds each release from its tag, so a broken link in a release's docs fails every build until RDoculous's handling of that link changes or you set `check-links #false`. You can't fix a release's docs by changing them on trunk.

## What a site holds

| Path | What it holds |
| --- | --- |
| `index.html` | A list of the versions, with the latest release marked, each linking to its docs |
| `trunk/` | The docs of the files in your checkout, uncommitted changes included |
| `v1.2/` | The docs of the newest patch release of 1.2, such as `v1.2.1` |

RDoculous skips a tag with a prerelease or build part, such as `v1.3.0-rc.1`. A page keeps its path from one build to the next, such as `v1.2/doc/guide_md.html`, so a link to it keeps working after each release.

Each version's docs come from these of its files:

- its README, which is the main page, `index.html`, and is also at the path RDoc gives any other file's page, such as `README_md.html`;
- the other Markdown files at its root, such as `CHANGELOG.md`;
- the Markdown and RDoc pages in `doc/` and `docs/`;
- the Ruby files in `lib/`;
- the RBS signatures in `sig/`, except those in `sig/examples/`, which describe the examples;
- the Ruby and Markdown files in `examples/`, its examples.

In an RDoc page, or in a comment in `lib/`, RDoc puts the text of another of these files in place of an `:include:` directive. RDoc includes nothing for a file that isn't one of them, such as `Gemfile`, and says so on standard error. A build stops, and prints the page and the path, when the directive's path leads out of the version's files to a file elsewhere on your computer, such as `:include: ../../.ssh/id_ed25519`.

When RDoc can't parse one of a version's files, such as an RBS signature that RBS can't read, RDoculous leaves that file out of that version's docs and builds everything else. On standard error, it prints the version, the file's path in your project, and RDoc's first line of why:

```text
rdoculous: building v0.9.1
rdoculous: v0.9.1: leaving out sig/event.rbs, which RDoc can't parse: a.rbs:3:0...3:3: Syntax error: unexpected token for simple type, token=`end` (kEND)
```

The line and column in that message are those of the file's own text.

RDoc warns of what it can't make sense of in a version's files, such as a `:include:` of a file that isn't there, or an `rdoc-ref:` that leads to nothing. RDoculous prints each of RDoc's warnings on standard error, as one line that starts with the version, and standard output stays empty:

```text
rdoculous: building trunk
rdoculous: trunk: Couldn't find file to include 'notes.txt' from doc/guide.rdoc
rdoculous: trunk: doc/guide_rdoc.html: `rdoc-ref:Cart#total` can't be resolved for `Cart#total`
```

A warning that names a file, as the first does, names it by its path in your project. RDoc names the page that holds an unresolved `rdoc-ref:` by its path in the site, as the second does. A warning never stops the build.

A page can show or link to any other file of the version by its path from the page, as on GitHub, and RDoculous copies that file into the version's docs at the same path, so the link works on the site. In `docs/guide.md`, `![A chart](../images/chart.png)` shows `images/chart.png`, and in the README, `[the license](LICENSE.txt)` links to `LICENSE.txt`. A path that starts with a slash, such as `/doc/images/chart.png`, leads from the root of the version's files, as it does from the root of a repository on GitHub, so it shows the same image from any page. RDoculous copies only the files that a page shows or links to, and only from the version's files, never from elsewhere on your computer or through a symbolic link. Where RDoc writes a file of its own at the same path, such as `index.html`, RDoc's file stays.

RDoc sends a link to a Ruby, RDoc, or Markdown file to that file's page, so in `examples/cart/README.md`, `[the app](app.rb)` goes to the example's page, `app_rb.html`, and RDoculous leaves such a file out. A Markdown file in a folder other than `doc/`, `docs/`, and `examples/`, such as `.github/SECURITY.md`, has no page, so a link to one leads nowhere on the site. RDoculous finds the files in links and images written in Markdown or RDoc markup, not in an HTML tag such as `<img src="images/chart.png">`.

RDoc documents a Ruby file in `lib/` and an RBS file in `sig/` on the pages of the classes and modules in it, so a link to such a file leads to the page of the class or module whose name matches the file's path, by Ruby's convention for naming files. In `doc/guide.md`, `[the cart](../lib/shop/cart.rb)` and `[its types](../sig/shop/cart.rbs)` both lead to the page of `Shop::Cart`, `Shop/Cart.html`, and `lib/shop/html_receipt.rb` leads to `Shop::HTMLReceipt`'s. When no class or module of the file's name has a page, the link leads to the page of the module whose name matches the file's folder, such as `Shop.html` for `lib/shop/version.rb`, and when no folder of the path matches one either, the link leads nowhere on the site. RDoculous leaves out such a link's fragment, such as `#L10`, which leads to lines of the file on GitHub.

Every page has a version switcher at the right of its header. Its button shows the version the page is part of, such as `v1.1.0`, and opens a list of trunk and every release, newest first, with the latest release marked `(latest)`. Each item links to the main page of that version's docs. The list is in the page's HTML, so it works without JavaScript. Since each build rebuilds every version, a new release appears in the switcher of every version's pages.

The sidebar lists your project's pages by their first heading, such as `Install the shop` for `doc/getting_started/install.md`, in the folders that hold them. A page with no heading shows its file's name. In each folder, the pages come first, in the order of their file names, and then the folders. The folders that hold the page you're reading are open, and that page is marked. The name of each folder links to the folder's index page.

`doc/`, `docs/`, `examples/`, and each folder in them have an index page, such as `docs/guides/index.html` or `examples/cart/index.html`. It shows the folder's path as its title, then links to each page in the folder, by the page's title, and to the index page of each folder in it. A folder with no page in it or below it, such as one that holds only images, has no index page.

Every page's title holds your project's name and the page's version, such as `shop v1.2.1`, in the HTML that a crawler or an AI agent reads without running JavaScript. The project's name is the `name` in your [settings](#settings), or else the name of its repository's folder.

> [!WARNING]
> Each build replaces the output folder whole. RDoculous refuses an output folder that holds files it didn't write, and a build that fails leaves the output folder as it was.

## Example pages

Each Ruby and Markdown file in `examples/` has a page, at the file's path with its dots made underscores, such as `examples/cart/app_rb.html` for `examples/cart/app.rb`. RDoc renders a Markdown example as it renders your other pages. A Ruby example's page shows the file's name as its title, then the file's leading comment, then its whole source, highlighted as Ruby. Its classes and methods stay out of your project's reference, and so do the classes in the signatures under `sig/examples/`, such as `sig/examples/cart/app.rbs`.

The leading comment is the first comment, on lines with no code, that comes before the example's code, that stands unindented with a blank line after it, or that sits right above a class, a module, or a constant. RDoc reads it as RDoc markup, as it reads a comment in `lib/`, and leaves out magic comments, directives, and the lines between `#--` and `#++`. A comment with no text left after that is never the leading comment, so a note between `#--` and `#++` is skipped.

In this `examples/cart/app.rb`, the comment above `CartApp` is the leading comment, though `require "shop"` comes before it:

```ruby
# frozen_string_literal: true

#--
# A note for the shop's maintainers.
#++

require "shop"

# Prints what's in the cart.
#
# Run it with <tt>ruby examples/cart/app.rb</tt>.
class CartApp
  def run = puts(Shop.cart)
end

CartApp.new.run
```

Its page shows `app.rb`, then "Prints what's in the cart." and the line after it, then a heading, `Source`, and the whole file.

The sidebar lists the examples in their folders, under `examples`, as it lists your other pages, and a Ruby example by its file's name. As on every page, the table of contents beside an example lists its headings. The site's search finds each example by its path, so a search for `cart` finds `examples/cart/app.rb`.

## Markdown as GitHub renders it

RDoculous changes how RDoc renders a project's Markdown, so a page reads the same on the site as on GitHub:

- A `<details>` block opens and closes, and the Markdown inside it, and inside any other HTML block, renders.
- A heading's anchor keeps its underscores, as GitHub's does, so a link to `reference.md#max_retries` reaches its heading.
- A link to the README, such as `../README.md#install`, reaches the main page.
- An image keeps its whole alt text, as plain text, so `![A **bold** chart](chart.png)` has the alt text `A bold chart`, and none of it shows beside the image. RDoc ends an alt text that holds a brace, `{` or `}`, at its first space, and shows the rest after the image.

## Reference

[docs/reference/cli.md](docs/reference/cli.md) lists every command, flag, and exit status. `rdoculous --help` prints the same.

## Build the app

On the kind of computer the app is for, such as a Mac with Apple silicon, run:

```console
$ bin/setup
$ mise x -- bin/build-app
```

The app is in `build/dist/rdoculous-PLATFORM/`, and its archive beside it. It holds the files that `rdoculous.gemspec` lists in `spec.files`, and `Gemfile`, `Gemfile.lock`, `fledge.kdl`, and `rdoculous.gemspec`. [How RDoculous builds its app](docs/contributors/building-the-app.md) says why.

## License

RDoculous is [MIT-0](LICENSES/MIT-0.txt), and its documentation [CC0-1.0](LICENSES/CC0-1.0.txt).
