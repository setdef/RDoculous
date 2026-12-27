<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# RDoculous documentation

RDoculous builds a docs site for a Ruby project from its Git repository: the README, the guides, and the API reference, for your latest commit and for your releases.

## Where to start

- **If you haven't used RDoculous yet,** follow [Build a docs site](tutorials/build-a-docs-site.md). You make a small Ruby project, build its site, and see a release get docs that stay as they were while the code moves on.
- **If you have a project to document,** [install RDoculous](how-to/install-rdoculous.md), then [publish your docs](how-to/publish-your-docs.md). If its repository holds several gems, [give each gem a site](how-to/document-several-gems.md).
- **If you build your docs with `rdoc` today,** read [what's different, and why](explanation/moving-from-rdoc.md), before you switch.
- **If a build has stopped,** find its message in [How to fix a build that stops](how-to/fix-a-build-that-stops.md).

## Find the page you need

| You want to | Go to | What you find there |
| - | - | - |
| Learn RDoculous by using it | [Tutorials](tutorials/README.md) | Lessons to follow from start to finish, on a practice project |
| Get something done in your project | [How-to guides](how-to/README.md) | Steps toward one goal, with the choices along the way |
| Check a fact while you work | [Reference](reference/README.md) | Every option, setting, path, and Markdown feature |
| Understand why it works this way | [Explanation](explanation/README.md) | Background to read away from the keyboard |

## Get help

If you're stuck, or a page here is wrong, say so on [the RDoculous forum](https://forum.setdef.com/c/rdoculous). Include the command you ran, what it printed, and what `rdoculous --version` prints. Report a security vulnerability as [SECURITY.md](../SECURITY.md) says instead.
