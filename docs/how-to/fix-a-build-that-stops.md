<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to fix a build that stops

When a build stops, RDoculous prints the reason last, and leaves your old site as it was. In a build of [several gems](document-several-gems.md), the reasons come under the name of each gem that failed. Find the message here by its words. If RDoculous doesn't install or start, [the installation guide has those messages](install-rdoculous.md#if-the-installation-fails). If the build works but the site is wrong, [go to the end of this page](#when-the-build-works-but-the-site-is-wrong).

## "links to …, which leads nowhere"

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: trunk/README_md.html links to docs/brewin.md, which leads nowhere
```
<!-- SPDX-SnippetEnd -->

Each line has the page, with its version first, and the link as RDoculous read it. `README_md.html` is the page of `README.md`, and a class's page is the class's name. A broken link in the main page shows twice, since `index.html` is that page too.

Look for the cause in this order:

1. **The path or the heading is wrong.** A path starts from the folder of the file that has the link. For a link to a heading, compare it with the heading's text: `#old-name` breaks when someone renames the heading. When the heading is the title of a `:section:`, the capitals have to match too. After the `@` of `README@Set+up`, `+` stands for a space, and you leave out punctuation such as `'`. There, RDoc also stops reading the heading at a letter outside ASCII, such as `é`, and at a `+` after a `.`. For such a heading, use braces, as in `{the notes}[rdoc-ref:README@Version+2.0+notes]`.
2. **RDoc can't find the name after `rdoc-ref:`.** It has to be a class, a method, a constant, or a page of your project. RDoc takes what comes right after a name as a part of it, so in `See rdoc-ref:Shop::Cart.` it looks for `Shop::Cart.` with the period. Write `See {Shop::Cart}[rdoc-ref:Shop::Cart].` If the names are of classes in another gem, turn this check off in each version from now on with `warn_missing_rdoc_ref: false` in [`.rdoc_options`](../reference/rdoc-options.md#options-that-differ-on-your-site).
3. **You haven't committed the file.** RDoculous sees only what is committed.
4. **You exclude the file** with [`exclude`](../reference/settings.md#exclude) in your settings. Use [`hide`](../reference/settings.md#hide) instead: the page stays, and only the sidebar leaves it out.
5. **The link leads to a folder without pages,** such as `lib/`. GitHub shows any folder, but [the site has an index only for folders that have pages](../reference/site.md#addresses-in-a-version). Link to a file in it, or to the folder on GitHub by its whole address.
6. **The link leads out of the repository,** such as `../../issues`. Write the whole address.
7. **The link leads out of [the project's root](../reference/settings.md#the-projects-root), and RDoculous doesn't know the address.** [It leads such a link to the repository's host](../reference/markdown.md#links-and-images) when `git remote -v` shows an address at GitHub, GitLab.com, or Codeberg. With another host, write the whole address.
8. **It isn't meant as a link.** A build passes over most code that RDoc makes a link of, such as `row[i]`, but [braces count as a link](#what-counts-as-a-link): in a comment, RDoc reads `{ |cup| cup }[0]` as the text "|cup| cup" with a link to `0`. Write it as code: `<tt>{ |cup| cup }[0]</tt>`. For a name with an `@`, such as `Shop@Home`, code isn't enough to keep RDoc from linking it: put a backslash before it, as in `\Shop@Home`.

### What counts as a link

A build stops only at a link that someone meant:

| Where | What counts |
| - | - |
| In a `.md` or `.markdown` file | Every link |
| In raw HTML | Every `href` of an `<a>` |
| In a comment, in an `.rdoc` or `.txt` file, and in a README without an extension | `{text}[target]`, `link:target`, `rdoc-ref:Name`, `word[target]` when the target is a URL or a file, and `Name@Heading` when what follows the `@` reads as a heading |
| In a comment in Markdown | The same, and `[text](target)` |
| In any other file of plain text, such as a `Gemfile` or a `LICENSE` | Nothing |

A file is a path or a name with a common extension, such as `docs/guide.md`, `Cart.html#top`, or `prices.csv`.

With anything else in its brackets, `word[target]` can be code, so it doesn't count: `row[i]`, `list[0]`, `heap[i/2]`, `ENV['PORT']`, `Dir['*.c']`, `param[#write]`, `row[user.id]`. Neither does a web address without `https://`, such as `www.example.com`, by itself in the text. RDoc makes links of all these, and [the build passes over them](#when-the-build-works-but-the-site-is-wrong).

RDoc links `Name@Heading` to a heading on the page of a class, a method, or a page of your project. What follows the `@` reads as a heading when it has a capital or a `+`, as in `Cart@Set+up` and `README@Usage`. None of these counts:

- A lowercase label, with hyphens or without, which can be a branch: `Shop@main`, `Shop@my-branch`, `README@usage`.
- `HEAD`, a version, a commit, or a date: `Shop@HEAD`, `Shop@v7`, `Shop@2.0.0.RC1`, `Shop@708656c7`, `Shop@2026-12-27`.
- A name in code, in `<tt>`, `<code>`, or backticks: `<tt>Cart@Set+up</tt>`.

The build passes over these too. RDoc doesn't link an e-mail address with a dot after its `@`, or a name that your project doesn't have, such as `actions/checkout@v7`, so those aren't links at all.

For images, see [What counts as an image](#what-counts-as-an-image).

### When the link is in an old release

A line that starts with a release, such as `v1.0/`, is about a link or an image in that release's tag, which you can't change. Choose what to give up:

| You give up | How |
| - | - |
| That page, in every version | `exclude "docs/old.md"`, if no other page links to it |
| The docs of that release and older ones | `oldest-version "1.1"` |
| The check, for every link and image in every version | `check-links #false` |

The first costs readers least. With the last, you won't hear about broken links and images that you could fix.

## "shows …, which leads nowhere"

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: trunk/README_md.html shows ./images/menu.png, which leads nowhere
```
<!-- SPDX-SnippetEnd -->

The page has an image whose file isn't on the site, so a reader would see a broken picture. The line has the image's address as the page has it, where the `images/menu.png` of a `.md` file is `./images/menu.png`.

Look for the cause in this order:

1. **The path is wrong.** In a file, it starts from the file's folder. In a comment, it starts from the folder of the class's page, which is `Shop/` for `Shop::Cart`, so start it with `/` to have it lead from [the project's root](../reference/settings.md#the-projects-root): `rdoc-image:/images/menu.png`. Capitals have to match too.
2. **You haven't committed the file.** RDoculous sees only what is committed.
3. **You exclude the file** with [`exclude`](../reference/settings.md#exclude) in your settings. Narrow the pattern so that it doesn't cover the image.
4. **The path is one of GitHub's,** such as `../../raw/main/menu.png`, which leads out of the repository. Write the path of the file, or the whole address.
5. **The file is in Git LFS.** The commit then has only a pointer to the image. Write the image's whole address.
6. **The release you're documenting came without the image.** The files of an installed gem can lack the images of its README. Build from the gem's repository instead.

If the line starts with a release, [choose what to give up](#when-the-link-is-in-an-old-release).

### What counts as an image

These count, in the same files as [links](#what-counts-as-a-link):

- An image in Markdown, `![text](address)`, and in RDoc's markup, `rdoc-image:address`.
- In raw HTML, the `src` of an `<img>`, and each address in a `srcset`.

The build passes over these:

- An address on another site, or one with a scheme, such as `data:`.
- In a comment or an `.rdoc` file, an address that starts with `/` when the project has no such file, because [it can lead to the rest of your website](../reference/site.md#addresses-in-a-version).
- A `cite` or a `longdesc`, which browsers hardly show to a reader.
- In RDoc's markup, a link to an image on your site, such as `{the menu}[images/menu.png]`. RDoc writes only its text, "the menu", without a link or an image. To show the image, write `rdoc-image:images/menu.png`.

## "shows …, which is outside the project's root"

The page has an image from another folder of your repository, such as `![Logo](../../logo.png)` in a gem's README, and a site never has files from outside [the project's root](../reference/settings.md#the-projects-root). Copy the image into the project's root and show the copy. When the image is on the web, you can give its whole address instead. If the line starts with a release, [choose what to give up](#when-the-link-is-in-an-old-release).

## "leads to …, a hidden file"

A link or an image leads to a file whose name, or whose folder's name, starts with a dot, such as `[settings](.env)`. Outside a Git repository, RDoculous can't tell whether such a file is private, so [it doesn't copy it to the site for a link alone](../reference/site.md#hidden-files). If the file is private, take the link out. If it's for your readers, list it in [a `.document` file](../reference/site.md#choose-the-files-yourself), or give it a name without a dot.

## "already exists, but it looks like it isn't an RDoc directory"

The output folder has files that neither RDoculous nor `rdoc` put there, or it's empty. [RDoculous won't write into a folder that might be something else of yours](../reference/site.md#the-output-folder). Delete the folder if you don't need it, or choose another with [`--output`](../reference/command.md#-o---output-dir).

## "couldn't put the site in place"

RDoculous couldn't put the file at the start of the message into the output folder. Until a build ends without this message, the folder can have a mix of the old site and the new one. The message ends with the reason:

- **"Permission denied" on Windows:** another program has the file open and doesn't let a build write to it. Close the program, and build again. For a style sheet or a script, that can be any program that has it open, since the file can be a hard link to one of another RDoc on your computer, and a build never writes into that one.
- **"Permission denied" on Linux or macOS:** you can't write to the folder that the file is in. After a build in a container, its owner can be another user. Make it yours, as with `sudo chown -R "$USER" tmp/site`, and build again.
- **"File exists" or "Is a directory":** your site has a folder where the output folder has a file, or a file where it has a folder, and [a build never deletes anything](../reference/site.md#the-output-folder). Delete what is at the path, and build again.

## A line of `config.kdl`

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: .config/rdoculous/config.kdl:4: theme takes aliki or folio or kumiko, not "sepia"
```
<!-- SPDX-SnippetEnd -->

The number is the line of the mistake. [The settings file](../reference/settings.md) has what each setting takes. Two of these messages have causes elsewhere:

- **"has no setting named"** can mean that your RDoculous is older than the setting. Compare `rdoculous --version` with the version in your CI.
- **"takes the path of a plain file in the commit that HEAD points to"** means that you haven't committed the style sheet or template, or that the path doesn't start from [the project's root](../reference/settings.md#the-projects-root).

## "the docs at the site's root have …"

With [`root "latest"`](../reference/settings.md#root) or `root "trunk"`, your docs share the root with [the folders that the site needs](../reference/site.md#folders), such as `latest/`, `libraries/`, and `v1.2/`. A file that your docs show or link to is in a folder of the same name. Rename your folder, or go back to `root "index"`.

## "has HTML that a browser could read in more than one way"

The Markdown file has raw HTML with a tag where a browser doesn't expect one, such as a `<script>` after a `<frameset>`. Take out the element in the message, which comes after `on_tag_name`.

## "includes …, which is outside the version's files"

An `:include:` leads out of [the project's root](../reference/settings.md#the-projects-root), and [RDoculous won't publish a file from elsewhere on your computer](../explanation/your-code.md#what-it-could-publish-by-accident). Copy the text into your project, commit it, and include that file.

## "RDoc can't read .rdoc_options"

The rest of the line is RDoc's reason. `rdoc` stops at the same mistake. The file is YAML, with [the options that RDoc has](../reference/rdoc-options.md), and `exclude` takes a list of patterns, not one pattern.

## "git … failed"

The rest of the line is Git's reason. These two are common:

- **"bad revision 'HEAD'"**: the repository has no commits yet. Make one.
- **"detected dubious ownership"**: another user owns the folder, as often happens in a CI container. Run the `git config` command that Git prints.

## A line of your front page template

A message that starts with the path of your template, such as `docs/.front-page.html.erb:12:`, is an error in its Ruby. [The front page template](../reference/front-page-template.md) has what a template can use.

## "its build ended early"

RDoculous builds each of several gems in a process, and the process of this gem ended before it had a result. What it printed comes before this line:

- **Nothing, or `Killed`, with `SIGKILL` in this line:** the computer may have run out of memory, and the system ended the process. Build fewer gems at once, with [`--jobs`](../reference/command.md#--jobs-n).
- **A Ruby backtrace:** see the next section.

## A Ruby backtrace

If its first line has `bundler` or `rubygems` in it, and no line before it starts with `rdoculous:`, Bundler or RubyGems stopped before it started RDoculous. [The installation guide has the common causes](install-rdoculous.md#if-the-installation-fails).

Any other backtrace is a bug in RDoculous. Post the whole output on [the RDoculous forum](https://forum.setdef.com/c/rdoculous), with your operating system and what `rdoculous --version` prints.

## When the build works but the site is wrong

- **A change isn't there.** Commit it, and build again.
- **A link works on your computer, and leads nowhere on your server.** When two folders or files of the site have names that differ only in case, [the disks of macOS and Windows usually have one name for the two](../reference/site.md#disks-that-ignore-case). Publish a site that was built on Linux, as in CI.
- **Releases are missing.** `git tag` has to list them, with a `v` and a version, such as `v1.2.0`, or in a form that [the `tags` setting](../reference/settings.md#tags) gives. [A shallow clone, which many CI services make](check-your-docs.md#check-every-pull-request), has no tags. Then check [`versions`](../reference/settings.md#versions) and [`oldest-version`](../reference/settings.md#oldest-version) in your settings. When the build prints "leaving out v1.2.0, whose commit doesn't have the project's folder", the release is older than [the folder that your settings are in](../reference/settings.md#the-projects-root). When it prints "leaving out v1.2.0, whose commit has nothing to document", [the release's commit has no file that gets a page](../reference/site.md#files-that-get-pages).
- **Trunk is missing,** and the build prints "leaving out trunk, which has nothing to document". The commit that you built from doesn't have [a file that gets docs](../reference/site.md#files-that-get-pages), or [`exclude`](../reference/settings.md#exclude) covers every one. Outside a Git repository, look at the files in the folder instead. A file that RDoc can't parse doesn't count: run `rdoc --dry-run` in the folder to see why.
- **A class or page is missing.** Look for a line in the output that starts with "leaving out". RDoc couldn't parse that file, and the line says where. Without such a line, [RDoc didn't choose the file](../reference/site.md#files-that-get-pages): it's in a folder called `test` or `spec`, a `.document` file doesn't list it, or `exclude` in `.rdoc_options` matches it. For a page, a [`section`](../reference/settings.md#section) that covers the file brings it back, in every version.
- **A class or page is there that you don't want.** [Keep the file out of your docs](keep-files-out.md), or only [an example's classes](show-your-examples.md#keep-the-examples-classes-out-of-the-api-reference).
- **The text of an `:include:` is missing.** RDoc prints "Couldn't find file to include" when the file isn't [where it looks](../reference/site.md#files-that-get-pages). Correct the path, or commit the file. An `:include:` of a symbolic link finds nothing in a Git repository, so give the path that the link leads to.
- **The build prints "leaving the raw HTML on … out of the link check".** A comment in Markdown has raw HTML with a tag where a browser doesn't expect one. The page has the HTML as `rdoc` writes it, but RDoculous can't read its links and images, so check them yourself, or take out the element that comes after `on_tag_name`.
- **Text such as `row[i]` is a link that leads nowhere.** RDoc makes a link of it, as `rdoc` does: the word "row", with a link to `i`. The build passes over it, since [nobody meant it as a link](#what-counts-as-a-link). To keep RDoc from linking it, write it as code, `<tt>row[i]</tt>`, which works in RDoc's markup and in a comment in Markdown. A name with an `@` needs a backslash too, since RDoc links it in code: `<tt>\Shop@v7</tt>` shows as `Shop@v7`, without a link. In a comment in Markdown, put a name that starts with `#` in backticks instead, as in `` `\#pay@v7` ``. If you did mean a link, put the text in braces, as in `{row}[#rows]` or `{usage}[rdoc-ref:README@usage]`, and the next build checks it. For `www.example.com`, write `https://www.example.com`.
- **An image in a comment is missing.** When its address starts with `/`, as in `rdoc-image:/docs/chart.png`, and [the project's root](../reference/settings.md#the-projects-root) has no such file, a browser looks for the image [at the root of your website](../reference/site.md#addresses-in-a-version). Correct the path, or commit the file.
- **Old folders are still there.** [A build never deletes anything](../reference/site.md#the-output-folder). Delete the output folder, and build again.
- **Diagrams show as text.** [Open the site through a web server](check-your-docs.md#look-at-the-site-on-your-computer), not from files on disk.
