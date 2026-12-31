<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# RDoculous

A docs site for your Ruby project, with docs for every version that people still use.

[![Release](https://img.shields.io/github/v/release/setdef/RDoculous?color=a2c93e)](https://github.com/setdef/RDoculous/releases/latest) [![Gem](https://img.shields.io/gem/v/rdoculous?color=a2c93e)](https://rubygems.org/gems/rdoculous) [![Platforms](https://img.shields.io/badge/platforms-Linux%20%7C%20macOS%20%7C%20Windows-a2c93e)](#compatibility) [![Tests](https://img.shields.io/github/actions/workflow/status/setdef/RDoculous/gate.yml?branch=trunk&label=tests)](https://github.com/setdef/RDoculous/actions/workflows/gate.yml?query=branch%3Atrunk) [![Downloads](https://img.shields.io/github/downloads/setdef/RDoculous/total?color=a2c93e)](https://github.com/setdef/RDoculous/releases) [![License: AGPL-3.0-or-later](https://img.shields.io/badge/license-AGPL--3.0--or--later-a2c93e)](#license)  
[![Docs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Frdoculous.setdef.com%2Fdocs%2Fllms.txt&search=v%5Cd%2B%5C.%5Cd%2B%5C.%5Cd%2B&label=docs&color=1d4ed8&logo=readthedocs&logoColor=white)](https://rdoculous.setdef.com/docs/) [![For agents: llms.txt](https://img.shields.io/badge/for%20agents-llms.txt-6d28d9?logo=markdown&logoColor=white)](https://rdoculous.setdef.com/docs/llms.txt) [![RDoc inside](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fsetdef%2FRDoculous%2Ftrunk%2Frdoculous.gemspec&search=%22rdoc%22%2C%20%22(.%2B)%22&replace=%241&label=RDoc%20inside&color=CC342D&logo=ruby&logoColor=white)](docs/explanation/which-rdoc.md)  
[![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

<picture>
<source media="(prefers-color-scheme: dark)" srcset="https://github.com/user-attachments/assets/8b588ab3-c866-472e-9dce-473751d89aa7">
<img alt="The page of a class named Teapot::Kettle. The versions trunk and v2.0.0 are at the top. Guides, examples, and classes are on the left, an example of the class's use and its members are in the middle, and its ancestors are on the right." src="https://github.com/user-attachments/assets/e69b39a5-ee9b-4d05-ad57-e3bd6b645adb">
</picture>

You release 2.0 and publish its docs. Everyone still on 1.4 now reads about methods they don't have.

RDoculous is for people who maintain a [Ruby](https://www.ruby-lang.org/) gem or app and care about those readers. It builds one site from your Git repository: your README, your guides, your examples, and your API reference, for your latest commit and for each minor version that you've tagged. Every page has a switcher between versions. You don't have to prepare anything: RDoculous reads the Markdown files and the comments that you've already written, in the releases that you've already made.

## How RDoculous compares

- **Docs for every version, back to your first.** [`rdoc`](https://ruby.github.io/rdoc/) and [YARD](https://yardoc.org/) document the files in front of them, so the docs of 2.0 replace those of 1.4. RDoculous builds both, and all the versions before them, from your Git tags.
- **A tag is all it takes.** With [Docusaurus](https://docusaurus.io/docs/versioning), each version is another copy of your docs folder in your repository. With [mike](https://github.com/jimporter/mike), for [MkDocs](https://www.mkdocs.org/), you deploy each version by itself, and its pages stay as they were on that day. With RDoculous, you push the tag. Each build makes every version again, so a better theme reaches your oldest docs too.
- **Your README as GitHub shows it.** `rdoc` and YARD print a GitHub alert as `[!WARNING]`, math as `$x^2$`, and a [Mermaid](https://mermaid.js.org/) diagram as its source. RDoculous draws all three.
- **Guides and API reference in one place.** [Jekyll](https://jekyllrb.com/) and Docusaurus build pages from Markdown, so your classes need another tool and another site. RDoculous puts guides, examples, and classes in one sidebar.
- **You hear about a broken link before your readers do.** `rdoc` and YARD build a site with a dead link in it and report success. RDoculous stops, prints the page and the link, and leaves your old site as it was.
- **Your site, at your address.** On [RubyDoc.info](https://www.rubydoc.info/), a gem's docs have the look of every other gem's, and only the files that you packed into the gem. With RDoculous, you choose the theme, the front page, the order of the guides, and the host.
- **AI agents can read it too.** Every page has a Markdown copy to paste into a conversation, and every version has an `llms.txt` that lists its copies.
- **Nothing to compile, and nothing in your bundle but RDoculous.** The `rdoc` gem brings [Prism](https://github.com/ruby/prism) and [RBS](https://github.com/ruby/rbs), with their C extensions. RDoculous has its Ruby and its RDoc inside, so your project can use any version of either.

Comments that you wrote for `rdoc` mean what they always have, because RDoculous has RDoc read them. [About moving from `rdoc`](docs/explanation/moving-from-rdoc.md) has what does change, and the reason for each difference.

## A first site

Here is a gem named Teapot. It has a README, one guide, one class, and two releases, `v1.0.0` and `v1.1.0`. With RDoculous [installed](#installation), in its folder:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```console
$ rdoculous build
rdoculous: building v1.1.0
rdoculous: building trunk
rdoculous: building v1.0.0
rdoculous: wrote the site to /home/you/teapot/tmp/site

Files:      3

Classes:    1 (0 undocumented)
Modules:    0 (0 undocumented)
Constants:  0 (0 undocumented)
Attributes: 0 (0 undocumented)
Methods:    2 (0 undocumented)

Total:      3 (0 undocumented)
100.00% documented

Elapsed: 0.2s
```
<!-- SPDX-SnippetEnd -->

Trunk is what RDoculous calls your latest commit, whatever your branch is called. The counts are RDoc's, of trunk. The site is a folder of static files:

| In `tmp/site` | What a reader finds |
| - | - |
| `index.html` | A list of the versions |
| `v1.0/`, `v1.1/` | The docs of each release |
| `latest/` | The docs of the latest release, at an address that stays right after the next one, for the links in your README |
| `trunk/` | The docs of your latest commit |

A larger project takes seconds too. RDoculous built the docs of [Rack](https://github.com/rack/rack)'s trunk and of six of its releases, from 2.0.9.4 to 3.2.9, in 14 seconds on an M1 Max, with the link check off. That's 857 pages.

To see finished sites, look at the docs of [RDoculous](https://rdoculous.setdef.com/docs/), [Fledge](https://fledge.setdef.com/docs/), and [Fount](https://motive-rb.github.io/Fount/).

## Compatibility

Your project can use any version of Ruby, and any RDoc or none, because RDoculous reads your code and never runs it. Your Ruby only installs the gem and starts it. If it's older than this table asks for, [install RDoculous from an archive](docs/how-to/install-rdoculous.md#from-an-archive), which doesn't need one. RDoculous takes types from RBS signatures, and shows YARD's tags, such as `@param`, as plain text.

| Your computer | RDoculous runs on | To install the gem, you need |
| - | - | - |
| Linux | x86_64 with glibc 2.28 or later, or ARM64 with glibc 2.39 or later | RubyGems 3.2.3 or later, or 3.3.21 or later for a project with RDoculous in its `Gemfile` |
| macOS | macOS 26 or later, on Apple silicon | The Ruby that comes with macOS, or a later one |
| Windows | Windows 11 or later, on x64 or ARM64 | Ruby 3.1 or later |

RDoculous needs [Git](https://git-scm.com/) on your `PATH`. It has no build for Alpine and other systems with musl, or for a Mac with an Intel processor. There, `gem install rdoculous` stops with a message that gives your platform, and so does `bundle install` in a project with RDoculous in its `Gemfile`.

## Installation

For any project on your computer:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install rdoculous
```
<!-- SPDX-SnippetEnd -->

The download is about 50 MB, since the gem has a Ruby and RDoc inside.

To give everyone on a project the same version, add it to the project's `Gemfile`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
bundle add rdoculous --strict --group development
```
<!-- SPDX-SnippetEnd -->

Then run it as `bundle exec rdoculous`. With `--strict`, Bundler writes the exact version, so that your pages change only when you choose a later RDoculous. If you commit `Gemfile.lock`, [add the systems of your team and your CI to it](docs/how-to/install-rdoculous.md#in-your-projects-gemfile).

[How to install RDoculous](docs/how-to/install-rdoculous.md) also covers the Ruby that comes with your system, [mise](https://mise.jdx.dev/), the archives that work without a Ruby, updates, and what each error message means.

## Usage

### Build your project's docs

In your project's folder, run `rdoculous build`, and open `tmp/site/index.html` in a browser. RDoculous builds what you've committed, so commit a change to see it. Add `tmp/` to your `.gitignore`.

If you've made releases, your first build may stop at a broken link in one of them, which you can't change any more. RDoculous prints each one:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: v1.0/README_md.html links to docs/brewin.md, which leads nowhere
```
<!-- SPDX-SnippetEnd -->

You can leave out that page, or the oldest releases, or [turn the check off](docs/how-to/fix-a-build-that-stops.md#when-the-link-is-in-an-old-release). Each is one line of settings.

### Choose what readers see

The settings are in `.config/rdoculous/config.kdl`, a file that you add to your project when you want something other than the defaults. It's written in [KDL](https://kdl.dev/), with one setting on a line:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
name "Teapot"
theme "folio"
oldest-version "1.0.0"
exclude "AGENTS.md" "docs/drafts"

section "Guides" path="docs/**"
section "Examples" path="examples/**" with-files="rb"
section "The project"
```
<!-- SPDX-SnippetEnd -->

This one gives the site a name and the theme in the picture, one of [three](docs/how-to/match-your-website.md#choose-a-theme), starts with version 1.0.0, and leaves out what isn't for readers. Its sidebar has the guides first, then a page for each example with its source code, then everything else. The settings count for every version, old releases included. [The settings file](docs/reference/settings.md) has all of them.

If your repository holds several gems, one build gives each gem a site, and writes a page that lists them. [How to document a repository that holds several gems](docs/how-to/document-several-gems.md) has the steps.

### Publish the site

On [GitHub Pages](https://docs.github.com/en/pages), RDoculous has a workflow that builds your site and publishes it. You add one file that calls it, which [How to publish your docs](docs/how-to/publish-your-docs.md#to-github-pages) has for you to copy. For any other host, have your CI fetch the whole history with its tags, run `rdoculous build`, and upload the folder. The links in the site are relative, so it works at any address.

### Release

Push a tag, such as `v1.2.0`. The workflow adds the docs of 1.2 to the site, moves `latest/` to them, and leaves 1.1 in the switcher for the people who still use it. If your tags have another form, [say so in the settings](docs/reference/settings.md#tags).

## Documentation

[The docs site](https://rdoculous.setdef.com/docs/) is built with RDoculous, from these pages:

- [Build a docs site](docs/tutorials/build-a-docs-site.md): a lesson that goes from an empty folder to a site with two versions.
- [How-to guides](docs/how-to/README.md): one task each, such as publishing, checking links in pull requests, arranging the sidebar, showing examples, and keeping files out.
- [Reference](docs/reference/README.md): the command, every setting, which files get pages at which addresses, and the Markdown that works.
- [Explanation](docs/explanation/README.md): what changes when you move from `rdoc`, why every version is built again, and what RDoculous does with your code.
- [Changelog](CHANGELOG.md): what changed in each release.

## Reporting problems

Ask questions and report bugs on [the RDoculous forum](https://forum.setdef.com/c/rdoculous). Include the command that you ran, everything it printed, your operating system, and what `rdoculous --version` prints. Report a security vulnerability privately, as [the security policy](SECURITY.md) says.

## Contributing

[CONTRIBUTING.md](https://github.com/setdef/RDoculous/blob/trunk/CONTRIBUTING.md) has the rules for changing RDoculous, which are the same for people and for AI agents. To send a patch, email it with `git send-email` to `replies+rdoculous@forum.setdef.com`, and it becomes a topic on [the forum](https://forum.setdef.com/c/rdoculous). [git-send-email.io](https://git-send-email.io) shows how to set that up. GitHub Issues are open to the project's collaborators only.

## License

RDoculous is free software under the [GNU Affero General Public License](LICENSES/AGPL-3.0-or-later.txt), version 3 or later, and its documentation is under [CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt). You can copy the code examples in the documentation into your project without giving credit, since they're under [MIT-0](LICENSES/MIT-0.txt). So is the code that [RDoc](https://ruby.github.io/rdoc/) could use, for its maintainers to take. The folio and kumiko themes are under the [MIT License](LICENSES/MIT.txt). Each file's license is in its header or in [REUSE.toml](REUSE.toml), as the [REUSE Specification](https://reuse.software/) describes.

None of this limits what you do with your docs. The text of a site that you build stays under your license, and nothing in the site is under the AGPL. What RDoculous adds is under the MIT License, and files from other projects, such as [MathJax](https://www.mathjax.org/), are under theirs. RDoculous puts the notices that these licenses ask for into the site, so publish it whole.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

All of RDoculous (its code, tests, and documentation, this README included) was requested. Agents built it from my goals and decisions. In place of review, the project's rules require tests that cover every line and branch of its Ruby, mutation testing of those tests once a week, a type check, and a set of checks before each commit. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
