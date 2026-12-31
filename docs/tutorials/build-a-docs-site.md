<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Build a docs site

In this lesson we make a small Ruby project, build its docs site, and release a version of it. At the end, the site has two versions of the docs, and we switch between them.

You need a computer that [RDoculous runs on](../how-to/install-rdoculous.md#systems-that-rdoculous-runs-on), with Ruby, a text editor, a terminal, and Git, set up with your name and email address. On Windows, you need Windows 11 or later. In PowerShell, every command works as written.

## Install RDoculous

RDoculous is a gem, so we install it as we would any other:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install rdoculous
```
<!-- SPDX-SnippetEnd -->

It's about 50 MB, so the download can take a moment. Then we check that it's there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous --version
```
<!-- SPDX-SnippetEnd -->

We see `rdoculous` and a version number. If either command fails, look for its message [in the installation guide](../how-to/install-rdoculous.md#if-the-installation-fails).

## Make a project

First, we make a folder for the project, and a Git repository in it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git init teapot
cd teapot
mkdir lib
```
<!-- SPDX-SnippetEnd -->

Save this as `README.md`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
# Teapot

Teapot brews tea in Ruby.
```
<!-- SPDX-SnippetEnd -->

Save this as `lib/teapot.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Brews tea, one pot at a time.
class Teapot
  # Pours a cup of tea.
  def pour
    "A cup of tea"
  end
end
```
<!-- SPDX-SnippetEnd -->

RDoculous writes sites into `tmp/`, which doesn't belong in Git. So save this as `.gitignore`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
tmp/
```
<!-- SPDX-SnippetEnd -->

Now we commit all three files:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git add .
git commit -m "Brew tea"
```
<!-- SPDX-SnippetEnd -->

## Build the site

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous build
```
<!-- SPDX-SnippetEnd -->

After a few seconds, we see where the site is:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: building trunk
rdoculous: wrote the site to /home/you/teapot/tmp/site

Files:      2

Classes:    1 (0 undocumented)
Modules:    0 (0 undocumented)
Constants:  0 (0 undocumented)
Attributes: 0 (0 undocumented)
Methods:    1 (0 undocumented)

Total:      2 (0 undocumented)
100.00% documented

Elapsed: 0.2s
```
<!-- SPDX-SnippetEnd -->

The rest is RDoc, counting our code. Our class and its method both have a comment, so all of it is documented.

Open `tmp/site/index.html` in your browser. The page is titled "teapot documentation", and it lists one version, **trunk (latest)**. [Trunk is what RDoculous calls your latest commit](../explanation/versions.md#trunk-and-latest).

Follow the link. There's our README, as it would look on GitHub. In the sidebar, under **Classes and Modules**, choose **Teapot**, and we see that the comments from `lib/teapot.rb` have become the class's documentation.

## Change a page

Let's say more in the README. Change `README.md` to this:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
# Teapot

Teapot brews tea in Ruby. It never boils over.
```
<!-- SPDX-SnippetEnd -->

Build again, and reload the README's page in the browser:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous build
```
<!-- SPDX-SnippetEnd -->

Nothing changed! The README still doesn't say that it never boils over. That's because RDoculous builds what you've committed, not what's in your editor. Let's commit, and build once more:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git commit -a -m "Describe the safety features"
rdoculous build
```
<!-- SPDX-SnippetEnd -->

Reload the page, and there's the new sentence. If you ever wonder why a change isn't on the site, check first whether you've committed it.

## Write a guide

A class's documentation says what each method does, but not how to brew a good cup. For that we write a guide. [RDoculous makes a page of every Markdown file in `docs/`](../reference/site.md#files-that-get-pages).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
mkdir docs
```
<!-- SPDX-SnippetEnd -->

Save this as `docs/brewing.md`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
# Brew a good cup

1. Warm the pot.
2. Add one spoon of leaves for each cup.
3. Wait four minutes, then call `Teapot#pour`.
```
<!-- SPDX-SnippetEnd -->

Readers need a way to find it, so we link to it from the README. Change `README.md` to this. The link has a mistake in it, which we make on purpose:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
# Teapot

Teapot brews tea in Ruby. It never boils over.

New to tea? Read [how to brew a good cup](docs/brewin.md).
```
<!-- SPDX-SnippetEnd -->

Commit, and build:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git add .
git commit -m "Explain how to brew"
rdoculous build
```
<!-- SPDX-SnippetEnd -->

This time the build fails:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: building trunk
rdoculous: trunk/README_md.html links to docs/brewin.md, which leads nowhere
rdoculous: trunk/index.html links to docs/brewin.md, which leads nowhere
```
<!-- SPDX-SnippetEnd -->

RDoculous checks every link, and stops when one is broken. Each line of the message has a page and the link on it. There are two lines because the README is both the first page, `index.html`, and a page at its own address. The site from our last build is still there, untouched, so readers would never have met the broken link.

The file is `brewing.md`, so change the link in `README.md`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
# Teapot

Teapot brews tea in Ruby. It never boils over.

New to tea? Read [how to brew a good cup](docs/brewing.md).
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git commit -a -m "Fix the link to the guide"
rdoculous build
```
<!-- SPDX-SnippetEnd -->

It builds. Reload the README's page and follow the link to the guide. Notice that the sidebar lists the guide too, by its heading, inside a folder called **Docs**.

## Release a version

Our teapot is ready for the world. In Git, a release is a tag, and RDoculous looks for tags such as `v1.0.0`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git tag v1.0.0
rdoculous build
```
<!-- SPDX-SnippetEnd -->

Now the lines that start with `rdoculous:` have two versions:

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

Open `tmp/site/index.html` again. It lists **trunk** and **v1.0.0 (latest)**. For now, both have the same docs.

## Move on from the release

Work goes on after a release. Let's teach the teapot to whistle. Change `lib/teapot.rb` to this:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Brews tea, one pot at a time.
class Teapot
  # Pours a cup of tea.
  def pour
    "A cup of tea"
  end

  # Whistles when the water is hot.
  def whistle
    "Wheee!"
  end
end
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git commit -a -m "Whistle"
rdoculous build
```
<!-- SPDX-SnippetEnd -->

Open `tmp/site/index.html`, choose **trunk**, and then the class **Teapot**. There's `whistle`. Now find the version switcher at the top of the page, and switch to **v1.0.0**. Open **Teapot** there: it can only pour.

That is what the versions are for. Someone who installed 1.0.0 reads about the teapot they have, not the one we're still building.

## What you've made

You've built a docs site from nothing but a README, a guide, and the comments in your code, and it keeps up with your releases. Along the way you've seen the two things that surprise people most: RDoculous builds what you've committed, and it stops at a broken link.

Try tagging `v1.1.0` and building again. Which versions do you expect to see?

When you're ready, do the same for a project of yours, or look through the [how-to guides](../how-to/README.md) for what you'd like the site to do.
