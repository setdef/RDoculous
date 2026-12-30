<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# RDoculous

RDoculous builds a documentation site for a Ruby project, with the docs of its releases side by side.

[![Release](https://img.shields.io/github/v/release/setdef/RDoculous?color=a2c93e)](https://github.com/setdef/RDoculous/releases/latest) [![Platforms](https://img.shields.io/badge/platforms-Linux%20%7C%20macOS%20%7C%20Windows-a2c93e)](#compatibility) [![Tests](https://img.shields.io/github/actions/workflow/status/setdef/RDoculous/gate.yml?branch=trunk&label=tests)](https://github.com/setdef/RDoculous/actions/workflows/gate.yml?query=branch%3Atrunk) [![Downloads](https://img.shields.io/github/downloads/setdef/RDoculous/total?color=a2c93e)](https://github.com/setdef/RDoculous/releases) [![License: AGPL-3.0-or-later](https://img.shields.io/badge/license-AGPL--3.0--or--later-a2c93e)](#license)  
[![Docs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Frdoculous.setdef.com%2Fdocs%2Fllms.txt&search=v%5Cd%2B%5C.%5Cd%2B%5C.%5Cd%2B&label=docs&color=1d4ed8&logo=readthedocs&logoColor=white)](https://rdoculous.setdef.com/docs/) [![For agents: llms.txt](https://img.shields.io/badge/for%20agents-llms.txt-6d28d9?logo=markdown&logoColor=white)](https://rdoculous.setdef.com/docs/llms.txt) [![RDoc inside](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fsetdef%2FRDoculous%2Ftrunk%2Frdoculous.gemspec&search=%22rdoc%22%2C%20%22(.%2B)%22&replace=%241&label=RDoc%20inside&color=CC342D&logo=ruby&logoColor=white)](docs/explanation/which-rdoc.md)  
[![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

<picture>
<source media="(prefers-color-scheme: dark)" srcset="https://github.com/user-attachments/assets/8b588ab3-c866-472e-9dce-473751d89aa7">
<img alt="The page of a class named Teapot::Kettle. The versions trunk and v2.0.0 are at the top. Guides, examples, and classes are on the left, an example of the class's use and its members are in the middle, and its ancestors are on the right." src="https://github.com/user-attachments/assets/e69b39a5-ee9b-4d05-ad57-e3bd6b645adb">
</picture>

Every release makes your docs wrong for somebody. Until you publish them again, they're too old for the people who upgraded. Once you do, they're too new for everyone who didn't. RDoculous is for maintainers of [Ruby](https://www.ruby-lang.org/) gems and apps who want to release often and be right for both. It builds the docs of each release from the README, the guides, and the comments in that release's files, and keeps them side by side on one site, where a reader can switch to the version they have. On [GitHub](https://github.com/), a workflow can publish the site again with every release.

## How RDoculous compares

- **Every version, not just the last one you published.** With [`rdoc`](https://ruby.github.io/rdoc/) or [YARD](https://yardoc.org/), you build one version's docs at a time, and publishing them replaces the ones before. With RDoculous, every minor version stays on the site, and your readers can switch between them on any page.
- **Catch broken links before your readers do.** With `rdoc`, a link to a missing file becomes a link to a missing page, and you hear nothing about it. With RDoculous, the build stops, and shows you the page and the link.
- **Write for GitHub, and you're done.** With `rdoc`, a GitHub warning is a quotation that starts with "[!WARNING]". With RDoculous, alerts, footnotes, emoji, math, and [Mermaid](https://mermaid.js.org/) diagrams look the way they do on GitHub.
- **Your address, your look.** [RubyDoc.info](https://www.rubydoc.info/) puts your docs on its site, in its design. With RDoculous, they're at an address of yours, in one of three themes, with your style sheet and your sidebar.
- **One site for your guides and your classes.** With [Jekyll](https://jekyllrb.com/) or [VitePress](https://vitepress.dev/), you get your guides, and have to find another tool for your API reference. With RDoculous, both share a sidebar, and a guide can link to a class.
- **AI agents welcome, too.** Every guide and every class has a copy in Markdown to paste into a conversation, with each method's signature and types. Every version has an `llms.txt` that lists its copies for an agent.

## Example

These commands make a project of two files, commit it, and tag a release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
mkdir -p teapot/lib && cd teapot
echo "# Teapot" > README.md
cat > lib/teapot.rb <<RUBY
# Brews tea, one pot at a time.
class Teapot
  # Pours a cup.
  def pour = "tea"
end
RUBY
git init --quiet && git add . && git commit --quiet -m "Brew tea"
git tag v1.0.0
```
<!-- SPDX-SnippetEnd -->

With RDoculous [installed](#installation), run `rdoculous build` there. It builds the project's site, and prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: building v1.0.0
rdoculous: building trunk
rdoculous: wrote the site to /home/you/teapot/tmp/site
```
<!-- SPDX-SnippetEnd -->

After that, it counts your classes and methods as `rdoc` does, and says that they're `100.00% documented`.

Open `tmp/site/index.html` in a browser. The page lists v1.0.0 and trunk, which is RDoculous's word for your latest commit. Each leads to the README, and to a page for the class `Teapot` with your comments on it. If you give `Teapot` another method, commit, and build again, trunk's docs have the method and those of v1.0.0 don't.

## Compatibility

RDoculous is an app that brings its own Ruby. It reads your project's code without running it, so the project can use any version of Ruby, and you don't add anything to its `Gemfile`. It has [RDoc](https://ruby.github.io/rdoc/) inside, so comments that you wrote for `rdoc` mean what they always have. A few other things differ from `rdoc`, and [each has a reason](docs/explanation/moving-from-rdoc.md). Types come from [RBS](https://github.com/ruby/rbs) signatures, and YARD's tags, such as `@param`, show as plain text.

| System | What RDoculous needs there |
| - | - |
| Linux on x86_64 | [Git](https://git-scm.com/), and glibc 2.28 or later |
| Linux on ARM64 | Git, and glibc 2.39 or later |
| macOS 26 or later, on Apple silicon | Git |
| Windows on x64 or ARM64 | Git |

The site is a folder of static files, which any web host can serve.

## Installation

On Linux on x86_64, these commands download the latest release, check it, and put `rdoculous` in `~/.local/bin`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
curl --location --remote-name-all https://github.com/setdef/RDoculous/releases/latest/download/{rdoculous-x86_64-linux.tar.gz,SHA256SUMS}
sha256sum --check --ignore-missing SHA256SUMS
mkdir -p ~/.local/opt ~/.local/bin
tar -xzf rdoculous-x86_64-linux.tar.gz -C ~/.local/opt
ln -sf ~/.local/opt/rdoculous-x86_64-linux/rdoculous ~/.local/bin/rdoculous
```
<!-- SPDX-SnippetEnd -->

[How to install RDoculous](docs/how-to/install-rdoculous.md) has the commands for ARM64, macOS, and Windows, and the settings for a project that installs its tools with [mise](https://mise.jdx.dev/).

## Usage

In your project's folder, run `rdoculous build`. You don't have to change your project first. RDoculous finds your releases by their [Git](https://git-scm.com/) tags, such as `v1.2.0` or [another form that you give](docs/reference/settings.md#tags), and builds the docs of the highest one in each minor version. It builds what you've committed, so commit a change before you look for it on the site.

The first build may stop at a link that leads nowhere, perhaps in a release from years ago. The message has the page and the link, and [How to fix a build that stops](docs/how-to/fix-a-build-that-stops.md) says how to fix each cause, and what to do when the link is in a release that you can't change.

When you want to arrange the site, write `.config/rdoculous/config.kdl`, a settings file in the [KDL](https://kdl.dev/) format. It's optional, and so is every line in it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
theme "folio"
exclude "AGENTS.md"
section "Guides" path="docs/**"
section "Examples" path="examples/**" with-files="rb"
```
<!-- SPDX-SnippetEnd -->

With these lines, the site has the theme in the picture, and `AGENTS.md` isn't on it. The sidebar has a section for your guides and another for your example programs, where every Ruby file has a page with its source.

To publish on [GitHub Pages](https://docs.github.com/en/pages), add a workflow that calls the one in this repository. GitHub then builds and publishes your site whenever you push a release's tag. [How to publish your docs](docs/how-to/publish-your-docs.md) has the workflow, and what to do for any other host.

If your repository holds several gems, one build gives each a site with the versions of that gem, and writes a page that lists them all. [How to document a repository that holds several gems](docs/how-to/document-several-gems.md) shows how to set that up and publish it.

## Documentation

If you'd like to be shown around, [Build a docs site](docs/tutorials/build-a-docs-site.md) is a lesson that takes you from an empty folder to a site with two versions. For everything else:

- [How-to guides](docs/how-to/README.md), for a goal you have in mind, such as arranging the sidebar or choosing which versions to show
- [Reference](docs/reference/README.md), for every option, setting, and address, and the Markdown that works
- [Explanation](docs/explanation/README.md), for why RDoculous works as it does, and what it does with your code
- [Changelog](CHANGELOG.md), for what changed in each release

The same pages are on [a site that RDoculous built](https://rdoculous.setdef.com/docs/).

## Getting help

Ask questions and report problems on [the RDoculous forum](https://forum.setdef.com/c/rdoculous). When something goes wrong, post the command you ran, everything it printed, what `rdoculous --version` prints, and which operating system you're on. If you've found a security vulnerability, report it privately, as [the security policy](SECURITY.md) explains.

## Contributing

[CONTRIBUTING.md](https://github.com/setdef/RDoculous/blob/trunk/CONTRIBUTING.md) has the rules for changing RDoculous, which are the same for people and for AI agents. To send a patch, email it with `git send-email` to `replies+rdoculous@forum.setdef.com`, and it becomes a topic on [the forum](https://forum.setdef.com/c/rdoculous). [git-send-email.io](https://git-send-email.io) shows how to set that up. GitHub Issues are open to the project's collaborators only.

## License

RDoculous is free software under the [GNU Affero General Public License](LICENSES/AGPL-3.0-or-later.txt), version 3 or later, and its documentation is under [CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt). You can copy the code examples in the documentation into your project without giving credit, since they're under [MIT-0](LICENSES/MIT-0.txt). So is the code that [RDoc](https://ruby.github.io/rdoc/) could use, for its maintainers to take. The folio and kumiko themes are under the [MIT License](LICENSES/MIT.txt). Each file's license is in its header or in [REUSE.toml](REUSE.toml), as the [REUSE Specification](https://reuse.software/) describes.

None of this limits what you do with your docs. The text of a site that you build stays under your license, and nothing in the site is under the AGPL. What RDoculous adds is under the MIT License, and files from other projects, such as [MathJax](https://www.mathjax.org/), are under theirs. RDoculous puts the notices that these licenses ask for into the site, so publish it whole.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

All of RDoculous (its code, tests, and documentation, this README included) was requested. Agents built it from my goals and decisions. In place of review, the project's rules require tests that cover every line and branch of its Ruby, mutation testing of those tests once a week, a type check, and a set of checks before each commit. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
