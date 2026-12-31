<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to document a repository that holds several gems

In a repository that holds several gems, or monorepo, each gem has a folder, and often tags with its name, such as `shop-cart/v1.2.0`. One build gives each gem a site with the docs of that gem's releases, and writes a page that lists them all. The sites are beside each other, such as at `https://you.github.io/shop/shop-cart/` and `https://you.github.io/shop/shop-api/`, and the list is at `https://you.github.io/shop/`.

If you build your gems' sites with a script today, [move from the script](#move-from-a-script) instead.

## Build the sites

1. At the root of your repository, save this as `.config/rdoculous/config.kdl`, with the name of your project in place of "Shop":

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```kdl
   name "Shop"

   gems "gems/*"
   ```
   <!-- SPDX-SnippetEnd -->

   `gems` takes [patterns of folders](../reference/settings.md#gems). If your gems' folders are at the root of the repository, write `gems "*"`.

2. Save a settings file in the folder of each gem, here as `gems/shop-cart/.config/rdoculous/config.kdl`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```kdl
   tags "shop-cart/v*"
   ```
   <!-- SPDX-SnippetEnd -->

   That's the name of a release's tag, [with `*` in place of the version](../reference/settings.md#tags). If you release all your gems together, under tags such as `v1.2.0`, save an empty file. A folder without a settings file doesn't get a site, so you can take the gems one at a time.

3. Build from the root of the repository:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   rdoculous build
   ```
   <!-- SPDX-SnippetEnd -->

   RDoculous builds several gems at once, and prints what it did for each when it's done with it:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```text
   rdoculous: leaving out gems/shop-old, which has no settings file
   rdoculous: reading the gems, 2 in all
   rdoculous: building shop-api
   rdoculous: building shop-cart
   rdoculous: shop-api: building trunk
   rdoculous: built shop-api, 1 of 2
   rdoculous: shop-cart: building v1.1.0
   rdoculous: shop-cart: building trunk
   rdoculous: shop-cart: building v1.0.0
   rdoculous: built shop-cart, 2 of 2
   rdoculous: wrote the sites and their list to /home/you/shop/tmp/site
   ```
   <!-- SPDX-SnippetEnd -->

4. Open `tmp/site/index.html` in a browser. It leads to each gem's site, which has the README, the guides, and the classes in the gem's folder, and nothing from the rest of the repository.

If the output has trunk alone for a gem, compare `tags` in its settings with what `git tag` prints.

A link out of a gem's folder, such as `../../LICENSE`, [leads to the file on GitHub, GitLab.com, or Codeberg](../reference/markdown.md#links-and-images). If your repository is on another host, the build stops at such a link: write its whole address. The build also stops at an image from outside the gem's folder. Copy the image into the folder.

## Write once what the gems share

Settings in the block of `gems` count for every gem:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
name "Shop"
theme "folio"
style-sheet "docs/shop.css"

gems "gems/*" {
  versions "minor"
  exclude "AGENTS.md" "docs/contributors"
}
```
<!-- SPDX-SnippetEnd -->

| Where you write a setting | What it's about | Where its paths start |
| - | - | - |
| In the root's file, inside the block | Every gem | In each gem's folder |
| In the root's file, outside the block | The list. [`theme`, `style-sheet`, and `version-index`](../reference/settings.md#for-every-gem) are also for each gem that doesn't have its own. | At the root |
| In a gem's file | That gem | In the gem's folder |

So one `docs/shop.css` styles the list and every site, and `exclude "docs/contributors"` leaves out `gems/shop-cart/docs/contributors`, and the same folder of every other gem.

A gem's file can add to the block. When both have an `exclude`, both count, so a line for one gem doesn't bring back a file that the block leaves out. When both have a `versions`, the gem's counts. [The reference](../reference/settings.md#gems) has the rule for each setting.

## Change what the list says

For each gem, [the list](../reference/site.md#the-sites-of-several-gems) has:

- **Its name,** from [`name`](../reference/settings.md#name) in the gem's settings, or else the name of its folder. If `shop-cart` is in `gems/cart`, add `name "shop-cart"` to its file.
- **Its latest version.**
- **Its summary,** from [the gemspec in its folder](../reference/site.md#files-for-ai-agents), as that version has it. A summary that you write after a release shows with the next one. Before the first release, the list has the summary of your last commit.

To have your website's header there, or another order, [write the page with a template of yours](../reference/front-page-template.md#the-list-of-gems).

## Publish the sites

### To GitHub Pages

[RDoculous's workflow for GitHub Pages](publish-your-docs.md#to-github-pages) builds from the settings at the root of your repository, so it publishes the list and every site. Follow the steps there, with the form of your tags in the workflow:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
on:
  push:
    branches: [main]
    tags: ["*/v*"]
  workflow_dispatch:
```
<!-- SPDX-SnippetEnd -->

[Choose when to publish](publish-your-docs.md#choose-when-to-publish) as for one site. If GitHub refuses to deploy a tag, the rule that you add there is `*/v*`: in such a rule, `*` doesn't match a slash.

> [!WARNING]
> When you push more than three tags at once, [GitHub doesn't start a workflow for them](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#push). After you release many gems together, open **Actions** in your repository, choose **Docs**, and run the workflow yourself.

Each run builds the site of every gem, because what you publish replaces everything on GitHub Pages. So a broken link in one gem's docs holds up the docs of them all. To find it before that, [check every pull request](check-your-docs.md#check-every-pull-request). The workflow there works for several gems as it is.

To GitHub Pages, the sites of all your gems are one, which [can be no larger than 1 GB](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits). `du -sh tmp/site` prints their size. Each gem adds the docs of its versions. The scripts that draw math and diagrams, about 6.5 MB, are there once for all of them. To make the sites smaller, [drop old releases](choose-versions.md#drop-old-releases).

### To another host

[Fetch the whole history with every tag](publish-your-docs.md#to-another-host), run `rdoculous build` at the root, and upload the contents of `tmp/site`.

If you can replace one folder on the host, you don't have to build every site for each release. Build the gem that you released, from its folder:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cd gems/shop-cart
rdoculous build
```
<!-- SPDX-SnippetEnd -->

If RDoculous is in the `Gemfile` at the root, and the gem has a `Gemfile` too, Bundler finds the gem's first. Give it the root's: `BUNDLE_GEMFILE=../../Gemfile bundle exec rdoculous build`.

Then upload the contents of `gems/shop-cart/tmp/site` to the folder `shop-cart` there. Such a site has the shared settings, and also the files that the sites otherwise share, so it doesn't need what the others need. The list on the host still shows the gem's version from the last whole build.

## Publish the others when one gem's docs break

A build looks at every gem before it stops, and prints what's wrong under the name of each:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: shop-api:
rdoculous: trunk/README_md.html links to docs/brewin.md, which leads nowhere
rdoculous: trunk/index.html links to docs/brewin.md, which leads nowhere
rdoculous: built 1 of 2 gems
rdoculous: left /home/you/shop/tmp/site as it was
```
<!-- SPDX-SnippetEnd -->

[How to fix a build that stops](fix-a-build-that-stops.md) helps with each message. If you can't fix it now, publish the rest:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous build --keep-going
```
<!-- SPDX-SnippetEnd -->

The site of a gem that failed stays as it was in the output folder. The build still exits with 1.

> [!WARNING]
> On a CI runner, the output folder starts empty. There, a gem that failed is on neither the list nor the site that you publish, so don't use `--keep-going` where a publish replaces everything, as on GitHub Pages.

## Leave processors to other programs

A build works on as many gems at once as your computer has processors, and each takes memory. On a computer that does other work, or one that runs out of memory, set a lower number:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous build --jobs 2
```
<!-- SPDX-SnippetEnd -->

## Lead readers from one gem to another

A gem's site has no links to the others. From a README or a guide, link to another gem's docs by their whole address, [at `latest/`, which stays the same from release to release](choose-versions.md#link-to-the-docs-from-elsewhere):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
Take orders over HTTP with [shop-api](https://you.github.io/shop/shop-api/latest/).
```
<!-- SPDX-SnippetEnd -->

## Add a gem

Save a settings file in the gem's folder, and commit it. If no pattern in `gems` covers the folder yet, add one. Until the gem's first release, its site has trunk alone.

## Rename a gem

Give the new name and both forms of the tags, so that the releases under the old name stay on the site:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
name "shop-basket"
tags "shop-basket/v*" "shop-cart/v*"
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> Keep the name of the gem's folder, here `gems/shop-cart`. If you rename it, RDoculous [leaves out the releases that don't have the folder](../reference/settings.md#the-projects-root), which are all those from before. The site moves to another address too, and links to the old one break.

## Move from a script

If a script of yours runs `rdoculous build` in each gem's folder, it goes on working. To have RDoculous do its work:

1. Save the settings file with `gems` at the root, as in [Build the sites](#build-the-sites). The addresses stay the same when your script puts each site in a folder with the name of the gem's folder.
2. Move the lines that are the same in every gem's file [into the block](#write-once-what-the-gems-share), and `theme`, `style-sheet`, and `version-index` to the root's file. Then delete the copies of the style sheet and the template from the gems' folders.
3. If each gem's file has a `canonical-root` that ends with the gem's folder, delete it, and write the part that they share in the root's file: `canonical-root "https://example.com/docs/"`.
4. Run `rdoculous build` at the root, and look at the list and a few sites in `tmp/site`.
5. [Publish with RDoculous's workflow](#to-github-pages) in place of yours, and delete the script.
