# RDoculous

[![CI](https://github.com/setdef/RDoculous/actions/workflows/ci.yml/badge.svg?branch=trunk)](https://github.com/setdef/RDoculous/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/setdef/RDoculous)](https://github.com/setdef/RDoculous/releases)
[![Downloads](https://img.shields.io/github/downloads/setdef/RDoculous/total)](https://github.com/setdef/RDoculous/releases)
[![License](https://img.shields.io/badge/license-MIT--0-a2c93e)](LICENSES/MIT-0.txt)
[![Platforms](https://img.shields.io/badge/platforms-macOS%20%7C%20Linux-a2c93e)](#compatibility)
[![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/discussion)
[![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/bug)
[![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/announcement)
[![Conventional Commits](https://img.shields.io/badge/Conventional%20Commits-1.0.0-FE5196)](https://www.conventionalcommits.org/en/v1.0.0/)
[![Keep a Changelog](https://img.shields.io/badge/Keep%20a%20Changelog-1.1.0-E05735)](CHANGELOG.md)
[![Packaged with Fledge](https://img.shields.io/badge/packaged%20with-Fledge-a2c93e)](https://github.com/setdef/Fledge)
[![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

RDoculous builds a Ruby project's docs website with RDoc: the docs of trunk and of every release, with a menu of versions on every page.

RDoculous is a command-line program for people who maintain a Ruby gem, or another Ruby project, in git. In your project, run `rdoculous build`, and it writes a website of static files from your README, the other Markdown files at the project's root, your guides in `doc/` or `docs/`, the API reference that RDoc makes from your comments in `lib/` and `sig/`, and your examples in `examples/`. The site has those docs once for trunk, from your checkout, and once for each released minor version, from that version's newest `vX.Y.Z` tag. A reader picks the version they have installed from the menu at the top of any page. Tag a release and build again, and that release joins the menu on every page.

RDoculous reads each release from git without installing its bundle or running any of its code, so a release whose gems no longer install still gets its docs.

## Compared with RDoc, YARD, and RubyDoc.info

- [RDoc](https://ruby.github.io/rdoc/) and [YARD](https://yardoc.org) each build the docs of the files you give them: one version, from your checkout. RDoculous runs RDoc once for each version and renders every version with RDoc's Aliki theme. It adds the menu of versions, a page for each example, an index page for each folder of guides and examples, and a copy of each image or other file that a page shows or links to.
- [RubyDoc.info](https://rubydoc.info) serves docs that YARD builds, for gems on RubyGems.org and projects on GitHub, from its servers. RDoculous writes files that you host, renders your Markdown and comments with RDoc, and includes trunk beside your releases.

Links and images that work on GitHub work on the site. RDoculous copies each file that a page shows or links to into the site at the same path, resolves a path that starts with `/` from the project's root, as GitHub does, sends a link to your README to the version's main page, and sends a link to a Ruby file in `lib/` or an RBS file in `sig/` to the reference page of its class or module.

## A first build

This project, `shop`, has a README, one class in `lib/shop/cart.rb`, and three release tags. In its folder, run `rdoculous build`:

```console
$ git tag
v1.0.0
v1.1.0
v1.1.1
$ rdoculous build
rdoculous: building trunk
rdoculous: building v1.1.1
rdoculous: building v1.0.0
rdoculous: wrote the site to .../shop/tmp/site
```

RDoculous built trunk, then each minor version from its newest tag: `v1.1.1` for 1.1, and `v1.0.0` for 1.0. On the last line, RDoculous prints the full path of the site's folder, `tmp/site` in the project:

```text
tmp/site/
├── index.html    the site's front page, with a link to each version
├── trunk/        the docs in your checkout
├── v1.1/         the docs at tag v1.1.1
└── v1.0/         the docs at tag v1.0.0
```

Open `tmp/site/index.html` in a browser. It lists `trunk`, `v1.1.1 (latest)`, and `v1.0.0`, and each version's pages have the same list in their menu of versions.

## Compatibility

| System | Processor | Release archive |
| - | - | - |
| macOS 26 or newer | Apple silicon | `rdoculous-arm64-darwin.tar.gz` |
| Linux with glibc 2.39 or newer, such as Ubuntu 24.04 | x86-64 | `rdoculous-x86_64-linux.tar.gz` |
| Linux with glibc 2.39 or newer, such as Ubuntu 24.04 | ARM64 | `rdoculous-aarch64-linux.tar.gz` |

- RDoculous ships as an app, made with [Fledge](https://github.com/setdef/Fledge): an archive that contains the `rdoculous` command with the Ruby and the gems it runs on. You don't need Ruby to run it, and your project's Ruby version doesn't matter, since RDoculous never runs your code.
- RDoculous runs [git](https://git-scm.com), so it needs git on your `PATH`.
- RDoculous renders every version with RDoc 8.1.0, which the app carries, whatever version of RDoc your project's bundle locks.
- RDoculous reads releases only from tags named `vMAJOR.MINOR.PATCH`, such as `v1.2.3`. It skips other tags, such as `1.2.3` and `v2.0.0.rc1`.
- There is no app for Windows, for Intel Macs, or for Linux with musl, such as Alpine.

## Installation

In your project's folder, have [mise](https://mise.jdx.dev) install the newest release and record it in `mise.toml`:

```sh
mise use 'github:setdef/RDoculous[bin_path=.]'
```

To pin a version, add it at the end, as in `'github:setdef/RDoculous[bin_path=.]@0.1.3'`. Keep `bin_path=.`: without it, mise puts the app's `ruby`, `gem`, and `rake` on your `PATH`, and not `rdoculous`. If mise isn't [activated](https://mise.jdx.dev/getting-started.html) in your shell, run each command through it, as in `mise x -- rdoculous build`.

Without mise, download your system's archive from [the latest release](https://github.com/setdef/RDoculous/releases/latest), check it against `SHA256SUMS`, unpack it, and run `rdoculous` from the folder it unpacks into.

## Usage

### Where your docs go

RDoculous makes a page of your README, of each other Markdown file at the project's root, of each Markdown and RDoc file in `doc/` or `docs/`, and of each Ruby and Markdown file in `examples/`. RDoc makes the API reference from your comments in `lib/` and `sig/`. Trunk is the files in your checkout, including changes you haven't committed, and each release is the files at its tag.

### Settings

Your project's settings go in `.config/rdoculous/config.kdl`, a file in [KDL](https://kdl.dev) 2, a configuration language. The file is optional, and so is each setting. A build uses the settings in your checkout for every version.

```kdl
name "Shop"
check-links #true
```

| Setting | Value | Without it |
| - | - | - |
| `name` | The project's name, for every page's title and the site's front page | The name of the repository's folder |
| `check-links` | `#true` to fail the build when a link between the site's pages, or to a heading on one, leads nowhere | RDoculous doesn't check links |

With `check-links`, RDoculous checks every version's pages, so a broken link in an old release's docs fails every build.

### Publishing on every release

`rdoculous build` writes the site into `tmp/site`, or into the folder you name with `--output`:

```sh
rdoculous build --output public
```

Each build replaces the output folder whole, and RDoculous refuses a folder that contains files it didn't write. The site is static files: put the output folder on any web host that serves files. Build again after you tag each release, and that release joins the menu on every page of every version.

RDoculous finds releases by the tags in your clone. GitHub's checkout action, [actions/checkout](https://github.com/actions/checkout), fetches one commit without its tags unless you set its `fetch-depth` or `fetch-tags`, so in a clone like that, fetch the tags before you build:

```sh
git fetch --tags
```

To upgrade RDoculous, change the version in `mise.toml`. The next build renders every version, the old releases included, with the RDoculous you upgraded to.

## Documentation

- [The command-line reference](docs/reference/cli.md) lists every command and flag of `rdoculous`, and what each exit status means.
- [`rdoculous.schema.kdl`](rdoculous.schema.kdl) is the schema that RDoculous checks your settings file against, with a description of each setting.
- [The changelog](CHANGELOG.md) lists what changed in each release.
- [The security policy](SECURITY.md) says how to report a vulnerability, and which releases get fixes.

## Getting help

- Ask questions and report bugs on [the RDoculous forum](https://forum.setdef.com/c/rdoculous). With a bug, include the output of `rdoculous --version`, your operating system and processor, your `.config/rdoculous/config.kdl`, the command you ran, and what it printed.
- Report a vulnerability privately, as [the security policy](SECURITY.md) says, never on the forum.

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) has the project's rules for every change. The pages in [`docs/contributors/`](docs/contributors/) are about how a build works, how the app is made, and how a release happens.

## License

RDoculous's code is under [MIT-0](LICENSES/MIT-0.txt), and its documentation is under [CC0-1.0](LICENSES/CC0-1.0.txt). MIT-0 permits anyone to use, copy, change, publish, and sell the code without conditions, not even credit.

The folder of a site you build contains your project's docs, RDoculous's style sheet, `rdoculous.css`, under MIT-0, and the style sheet and scripts of RDoc's Aliki theme, in `css/` and `js/`, under [RDoc's license](https://github.com/ruby/rdoc/blob/v8.1.0/LICENSE.rdoc): Ruby's license or GPL-2.0. The Ruby runtime in the app comes under the licenses that `notices/NOTICES.txt` in the archive lists.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

RDoculous's code, tests, documentation, and contributor guides, this README included, were requested. Agents built them from my goals and decisions, with little review of the diffs. In place of review, the project's rules require a test for every change in behavior, 100% line and branch coverage of every file, and passing type checks and lint before each push. Before each release, the full build passes on every platform the app ships for, and mutation testing finds that the tests catch every defect it makes. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
