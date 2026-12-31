<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# The `rdoculous` command

Build a Ruby project's docs site with RDoc: its README, its guides, and its API reference, for trunk and for its releases.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous [--help] [--version] [SUBCOMMAND]
```
<!-- SPDX-SnippetEnd -->

Without a command, `rdoculous` prints its short help on standard error.

## `rdoculous build`

Build the docs site of the project that the current folder is in.

In a git repository, RDoculous builds the docs of the commit that HEAD points to, which it calls trunk, and of releases, from tags such as v1.2.0, or those that the tags setting names. It leaves out changes you haven't committed. Without a settings file, the site has trunk and the highest release of each minor version. Outside a git repository, RDoculous builds the folder's files as they are.

RDoculous reads the project's settings from .config/rdoculous/config.kdl, committed or not. In a git repository, the project's root is the nearest folder with that file, from the current one up to the repository's root, or the repository's root when no folder has one. When that file has gems, RDoculous builds a site for each gem, and a list of them. In the folder of one of those gems, it builds that gem alone. RDoculous never publishes a file from outside the project's root. Unless you turn the link check off there, the build fails when a link leads nowhere or an image is missing.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous build [FLAGS]
```
<!-- SPDX-SnippetEnd -->

### `-o --output <dir>`

Write the site into this folder, a path from the current one. RDoculous makes a missing folder, and refuses one that has no created.rid, the file that RDoc and RDoculous leave in their output, even when the folder is empty. A build replaces files of the same name, and never deletes the others.

Default: `tmp/site`

### `--config <file>`

Read the settings from this file, a path from the current folder, and ignore those in the project's .config/rdoculous/config.kdl. The project's root stays the same, and the paths in the file start there, wherever the file is. In a repository that holds several gems, the file takes the place of the one in the folder that you build. At the root, the gems that its gems setting covers keep their files. In a gem's folder, it counts alone, without the root's settings.

### `--jobs <n>`

Build this many gems of a repository at once, when its settings have gems: a whole number, 1 or higher. By default, as many as the computer has processors. A lower number leaves processors and memory to other programs. With one site to build, it changes nothing.

### `--keep-going`

Put the sites of the gems that build into the output folder, also when others fail. A gem that failed keeps the site that it had there. The build still exits with 1. Without this flag, a build of several gems that fails leaves the output folder as it was.

### Examples

Build the site into tmp/site:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous build
```
<!-- SPDX-SnippetEnd -->

Build it into public:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous build --output public
```
<!-- SPDX-SnippetEnd -->

Build it with settings from outside the project:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous build --config ../website/rdoculous.kdl
```
<!-- SPDX-SnippetEnd -->

## `--help`

Print help, or a command's help after its name, and ignore the rest of the command line.

## `--version`

Print the version of RDoculous.

## Output

- **On standard error,** a build prints its progress, [text that RDoc took for a link](../how-to/fix-a-build-that-stops.md#what-counts-as-a-link), and the reason when it fails.
- **On standard output,** it ends with what RDoc counts in trunk, as `rdoc` does: the files, the classes, the methods, and how much of the code has comments. A build that fails doesn't print them, and neither does one of a site without trunk's docs, since nobody can add a comment to a release. Some of RDoc's warnings are on standard output too, and so is what `--help` and `--version` print.

A build of [several gems](settings.md#gems) works on some of them at once, and keeps the messages of each together:

- **On standard error,** it prints how many gems it's about to read, and then when it starts each one. When it's done with one, it prints that gem's messages and RDoc's warnings, each after the gem's name, and how many gems it's done with. At the end comes what went wrong, under the name of each gem that failed, in the order of the names.
- **On standard output,** it ends with RDoc's counts of each gem, under its name, in the same order.
- **On Ctrl-C,** it says so at once, ends its work on every gem, and leaves the output folder as it was.

## Exit statuses

| Status | Meaning |
| - | - |
| 0 | RDoculous built the site, or printed the help or the version |
| 1 | The build failed, and RDoculous printed the reason on standard error |
| 2 | The command line has a mistake or lacks a command |
| 130 | You stopped the build with Ctrl-C |

RDoculous never exits with 126 or 127. A shell, such as bash, exits with 127 when it can't find `rdoculous`, and with 126 when it can't start it. So in a script, either one means that RDoculous never ran, and not that a build failed.

When you installed [the gem](../how-to/install-rdoculous.md#with-gem-install), RubyGems or Bundler can also stop before it starts RDoculous, with another status, such as 1 when the `Gemfile` doesn't have RDoculous. On a Linux with [an older glibc than RDoculous needs](../how-to/install-rdoculous.md#systems-that-rdoculous-runs-on), the gem's command exits with 70 or 1. [The messages](../how-to/install-rdoculous.md#if-the-installation-fails) tell these from a failed build.
