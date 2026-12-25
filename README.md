# RDoculous

RDoculous builds a docs site for a Ruby project from its Git repository, with docs for your latest commit and for each minor version you've released.

[![Release](https://img.shields.io/github/v/release/setdef/RDoculous?color=a2c93e)](https://github.com/setdef/RDoculous/releases/latest) [![Docs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Frdoculous.setdef.com%2Fdocs%2Fllms.txt&search=v%5Cd%2B%5C.%5Cd%2B%5C.%5Cd%2B&label=docs&color=1d4ed8&logo=readthedocs&logoColor=white)](https://rdoculous.setdef.com/docs/) [![Platforms](https://img.shields.io/badge/platforms-Linux%20%7C%20Windows-a2c93e)](#compatibility) [![License: MIT-0](https://img.shields.io/badge/license-MIT--0-a2c93e)](LICENSES/MIT-0.txt) [![Tests](https://img.shields.io/github/actions/workflow/status/setdef/RDoculous/gate.yml?branch=trunk&label=tests)](https://github.com/setdef/RDoculous/actions/workflows/gate.yml?query=branch%3Atrunk) [![Downloads](https://img.shields.io/github/downloads/setdef/RDoculous/total?color=a2c93e)](https://github.com/setdef/RDoculous/releases)  
[![RDoc inside](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fsetdef%2FRDoculous%2Ftrunk%2Frdoculous.gemspec&search=%22rdoc%22%2C%20%22(.%2B)%22&replace=%241&label=RDoc%20inside&color=CC342D&logo=ruby&logoColor=white)](docs/explanation/which-rdoc.md) [![For agents: llms.txt](https://img.shields.io/badge/for%20agents-llms.txt-6d28d9?logo=markdown&logoColor=white)](https://rdoculous.setdef.com/docs/llms.txt) [![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/rdoculous/21/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

<picture>
<source media="(prefers-color-scheme: dark)" srcset="https://github.com/user-attachments/assets/8b588ab3-c866-472e-9dce-473751d89aa7">
<img alt="The page of a class on a docs site, with the versions v2.0.0 and trunk at the top, guides, examples, and classes on the left, the class's example and members in the middle, and its ancestors on the right." src="https://github.com/user-attachments/assets/e69b39a5-ee9b-4d05-ad57-e3bd6b645adb">
</picture>

You maintain a Ruby gem or app. You've written a README, some guides, and comments in your code. RDoculous turns them into one site, where the docs of each version come from the files of that release. Someone who has version 1.2 installed reads what was true in 1.2.

On the site, your readers get:

- **A version switcher** on every page, and an address, `latest/`, that always has the latest release's docs.
- **Your README and guides as they look on GitHub,** with alerts, footnotes, math, and [Mermaid](https://mermaid.js.org/) diagrams.
- **An API reference** from your comments and your [RBS](https://github.com/ruby/rbs) signatures, made by [RDoc](https://ruby.github.io/rdoc/), with a search.
- **Your example programs** as pages, with their source, if you want them there.
- **A Markdown copy of every page,** to paste into a conversation with an AI agent, and an `llms.txt` that lists the copies.

The picture shows the `folio` theme, one of three. Each has a light and a dark form.

## A first build

In your project's folder, run:

```sh
rdoculous build
```

For a project with one release, it prints:

```text
rdoculous: building v1.0.0
rdoculous: building trunk
rdoculous: wrote the site to /home/you/shop/tmp/site
```

Open `tmp/site/index.html` in your browser. "Trunk" is your latest commit. You don't have to write any settings, change your comments, or add RDoculous to your `Gemfile`.

If a link in your docs leads nowhere, the build stops, and prints the page and the link:

```text
rdoculous: trunk/README_md.html links to docs/brewin.md, which leads nowhere
```

## Alternatives

- **[`rdoc`](https://ruby.github.io/rdoc/)** comes with Ruby, and builds the docs of the files in front of you. RDoculous runs RDoc too, so your comments mean the same in both. It adds the other versions, GitHub's Markdown, and the link check.
- **[YARD](https://yardoc.org/)** reads types and descriptions from tags in comments, such as `@param`, and you can extend it with plugins and templates. RDoculous shows those tags as plain text, and takes types from RBS signatures. If your comments depend on tags, stay with YARD.
- **[RubyDoc.info](https://www.rubydoc.info/)** builds docs for published gems with YARD, and you don't have to set anything up. With RDoculous, you put the site at an address of yours, and choose how it looks and what is on it.
- **[Jekyll](https://jekyllrb.com/) and [VitePress](https://vitepress.dev/)** build any website from Markdown, with whatever design you give them. They don't read Ruby code, so the API reference has to come from another tool.

## Compatibility

RDoculous is an app that brings its own Ruby and RDoc. It reads your project's files without running them, so it doesn't matter which Ruby your project uses.

| RDoculous runs on | It needs |
| - | - |
| Linux on x86_64 | glibc 2.28 or later, and Git |
| Linux on ARM64 | glibc 2.39 or later, and Git |
| Windows on x64 or ARM64 | Git |

Any web host can serve the site, since it's a folder of static files. A version is a Git tag such as `v1.2.0`.

## Installation

On Linux on x86_64, download the latest release, check it, and link its command into a folder on your `PATH`:

```sh
curl --location --remote-name-all https://github.com/setdef/RDoculous/releases/latest/download/{rdoculous-x86_64-linux.tar.gz,SHA256SUMS}
sha256sum --check --ignore-missing SHA256SUMS
mkdir -p ~/.local/opt ~/.local/bin
tar -xzf rdoculous-x86_64-linux.tar.gz -C ~/.local/opt
ln -sf ~/.local/opt/rdoculous-x86_64-linux/rdoculous ~/.local/bin/rdoculous
```

[How to install RDoculous](docs/how-to/install-rdoculous.md) has the steps for ARM64, for Windows, and for a project that uses [mise](https://mise.jdx.dev/).

## From a first build to a published site

1. **Commit, then build.** RDoculous builds what you've committed, so a change that's only in your editor isn't on the site.

2. **Arrange the site,** if you want to. Settings go in `.config/rdoculous/config.kdl`, an optional file in the [KDL](https://kdl.dev/) format:

   ```kdl
   theme "folio"
   exclude "AGENTS.md"
   hide "CONTRIBUTING.md"

   section "Guides" path="docs/**"
   section "Examples" path="examples/**" with-files="rb"
   ```

   With these settings, the site has another theme, `AGENTS.md` isn't on it, and `CONTRIBUTING.md` is on it but not in the sidebar. The sidebar has a section for your guides, and one for your examples, where each Ruby file has a page that shows its source.

3. **Publish it.** On [GitHub Pages](https://docs.github.com/en/pages), a job of a few lines calls RDoculous's workflow, which builds the site and publishes it. For any other host, upload the folder. [How to publish your docs](docs/how-to/publish-your-docs.md) has both.

4. **Release as you always do.** Tag `v1.1.0`, and the next build has its docs too, beside those of 1.0.

## Documentation

- **[Build a docs site](docs/tutorials/build-a-docs-site.md)** is a lesson for your first time, on a practice project.
- **[How-to guides](docs/how-to/README.md)** take you to one goal each, such as arranging the sidebar, choosing which versions to show, or fixing a build that stops.
- **[Reference](docs/reference/README.md)** has every option, setting, and address, and the Markdown that works.
- **[Explanation](docs/explanation/README.md)** is about why it works this way, and what a build does with your code.
- **[Changelog](CHANGELOG.md)** lists what changed in each release.

The same pages are on [RDoculous's docs site](https://rdoculous.setdef.com/docs/), which RDoculous builds.

## Getting help

Ask questions and report problems on [the RDoculous forum](https://forum.setdef.com/c/rdoculous). For a problem, include the command you ran, everything it printed, what `rdoculous --version` prints, and your operating system. Report a security vulnerability privately, as [the security policy](SECURITY.md) says.

## Contributing

[CONTRIBUTING.md](https://github.com/setdef/RDoculous/blob/trunk/CONTRIBUTING.md) has the rules for working on RDoculous, for people and for AI agents.

## License

RDoculous's code is under [MIT-0](LICENSES/MIT-0.txt), and its documentation is under [CC0-1.0](LICENSES/CC0-1.0.txt). You can use, change, and share either without giving credit.

The sites that you build are yours. Each one also includes files by others, such as RDoc's theme and [MathJax](https://www.mathjax.org/), under licenses that ask for their notices to stay with them. RDoculous puts the notices in the site. The app includes Ruby and gems under their licenses, with their notices.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

All of RDoculous (its code, tests, and documentation, this README included) was requested. Agents built it from my goals and decisions. In place of review, the project's rules require tests that cover every line and branch of its Ruby, mutation testing of those tests before each release, a type check, and a set of checks before each commit. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
