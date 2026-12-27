<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to document a repository that holds several gems

In a repository that holds several gems, or monorepo, each gem has a folder, and often tags with its name, such as `shop-cart/v1.2.0`. Give each gem a site with the docs of that gem's releases, and publish the sites beside each other, such as at `https://you.github.io/shop/shop-cart/` and `https://you.github.io/shop/shop-api/`.

## Build one gem's site

1. Choose a gem, and save its settings in its folder, here as `gems/shop-cart/.config/rdoculous/config.kdl`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```kdl
   tags "shop-cart/v*"
   ```
   <!-- SPDX-SnippetEnd -->

   That's the name of a release's tag, [with `*` in place of the version](../reference/settings.md#tags). If you release all your gems together, under tags such as `v1.2.0`, save an empty file.

2. Build from the gem's folder:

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

   The lines of the output that start with `rdoculous:` list the gem's releases:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```text
   rdoculous: building v1.1.0
   rdoculous: building trunk
   rdoculous: building v1.0.0
   rdoculous: wrote the site to /home/you/shop/gems/shop-cart/tmp/site
   ```
   <!-- SPDX-SnippetEnd -->

3. Open `gems/shop-cart/tmp/site/index.html` in a browser. The site has the README, the guides, and the classes in the gem's folder, and nothing from the rest of the repository.

> [!WARNING]
> Without a settings file in the gem's folder, RDoculous builds the docs of the whole repository there, and doesn't tell you.

If the output has trunk alone, compare `tags` in your settings with what `git tag` prints.

A link out of the gem's folder, such as `../../LICENSE`, [leads to the file on GitHub, GitLab.com, or Codeberg](../reference/markdown.md#links-and-images). If your repository is on another host, the build stops at such a link: write its whole address. The build also stops at an image from outside the gem's folder. Copy the image into the folder.

## Choose the other settings

[All the settings](../reference/settings.md) work in a gem's folder, and [their paths start there](../reference/settings.md#the-projects-root): with `exclude "AGENTS.md"`, RDoculous leaves out `gems/shop-cart/AGENTS.md`. The site has the folder's name in its titles. If that isn't the gem's name, as when `shop-cart` is in `gems/cart`, add `name "shop-cart"`.

RDoculous reads one settings file for each site. To give every site the same theme, write the same `theme` line in each gem's file. [A style sheet](match-your-website.md#add-a-style-sheet) or [a front page template](replace-the-front-page.md) has to be in the gem's folder too, so commit a copy of it in each. A symbolic link to one file doesn't work, because RDoculous skips symbolic links.

## Build every gem's site

1. Save this script as `bin/docs`, with the name of your project in place of "Shop":

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   #!/bin/sh
   # Builds the docs site of each gem that has settings, in tmp/sites/.
   set -eu
   cd "$(dirname "$0")/.."
   sites=$PWD/tmp/sites
   rm -rf "$sites"

   links=""
   for settings in gems/*/.config/rdoculous/config.kdl; do
     folder=${settings%/.config/rdoculous/config.kdl}
     gem=${folder##*/}
     echo "Building the docs of $gem"
     (cd "$folder" && rdoculous build --output "$sites/$gem")
     links="$links<li><a href=\"$gem/index.html\">$gem</a></li>"
   done

   cat > "$sites/index.html" <<HTML
   <!DOCTYPE html>
   <html lang="en">
   <head>
   <meta charset="UTF-8">
   <meta name="viewport" content="width=device-width, initial-scale=1">
   <meta name="color-scheme" content="light dark">
   <title>Shop documentation</title>
   </head>
   <body>
   <h1>Shop documentation</h1>
   <ul>$links</ul>
   </body>
   </html>
   HTML
   ```
   <!-- SPDX-SnippetEnd -->

   If your gems' folders are at the root of the repository, write `*/.config/rdoculous/config.kdl` in the `for` line.

2. Make it executable, and run it:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   chmod +x bin/docs
   bin/docs
   ```
   <!-- SPDX-SnippetEnd -->

3. Open `tmp/sites/index.html`. It has a link to each gem's site, which is in a folder with the name of the gem's folder, such as `tmp/sites/shop-cart/`.

The script leaves out a gem without a settings file, so you can take the gems one at a time. It stops at the first gem whose build fails. Each run deletes `tmp/sites` first, so the site of a gem that you removed doesn't stay.

## Publish the sites

### To GitHub Pages

[RDoculous's workflow for GitHub Pages](publish-your-docs.md#to-github-pages) builds one site, from the repository's root. For several, have a workflow run your script:

1. In your repository on GitHub, open **Settings**, then **Pages**. Under **Build and deployment**, choose **GitHub Actions** as the **Source**.

2. Save this as `.github/workflows/docs.yml`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
   name: Docs

   on:
     push:
       branches: [main]
       tags: ["*/v*"]
     workflow_dispatch:

   permissions: {}

   # One run at a time, so that an older one can't publish last.
   concurrency:
     group: docs

   jobs:
     build:
       runs-on: ubuntu-latest
       permissions:
         contents: read
       env:
         RDOCULOUS: https://github.com/setdef/RDoculous/releases/download/v0.12.3
       steps:
         - uses: actions/checkout@v7
           with:
             # Trunk's docs are those of this branch, also when a tag starts the run.
             ref: ${{ github.event.repository.default_branch }}
             # RDoculous builds each release from its tag.
             fetch-depth: 0
             persist-credentials: false
         - name: Install RDoculous
           working-directory: ${{ runner.temp }}
           run: |
             curl --fail --location --remote-name-all "${RDOCULOUS}/rdoculous-x86_64-linux.tar.gz" "${RDOCULOUS}/SHA256SUMS"
             sha256sum --check --ignore-missing SHA256SUMS
             tar -xzf rdoculous-x86_64-linux.tar.gz
             echo "${RUNNER_TEMP}/rdoculous-x86_64-linux" >> "${GITHUB_PATH}"
         - name: Build the sites
           run: bin/docs
         - uses: actions/upload-pages-artifact@v5
           with:
             path: tmp/sites

     publish:
       needs: build
       runs-on: ubuntu-latest
       permissions:
         pages: write
         id-token: write
       environment:
         name: github-pages
         url: ${{ steps.deployment.outputs.page_url }}
       steps:
         - id: deployment
           uses: actions/deploy-pages@v5
   ```
   <!-- SPDX-SnippetEnd -->

   Change `main` if your default branch has another name, `"*/v*"` if your tags have another form, and `v0.12.3` to [the latest release of RDoculous](https://github.com/setdef/RDoculous/releases/latest).

3. Commit the workflow, the script, and the settings, and push them. When the run ends, its page has the address of the list of gems. Each gem's site is in its folder there.

[Choose when to publish](publish-your-docs.md#choose-when-to-publish) as for one site. If GitHub refuses to deploy a tag, the rule that you add there is `*/v*`: in such a rule, `*` doesn't match a slash.

> [!WARNING]
> When you push more than three tags at once, [GitHub doesn't start a workflow for them](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#push). After you release many gems together, open **Actions** in your repository, choose **Docs**, and run the workflow yourself.

Each run builds the site of every gem, because what you publish replaces everything on GitHub Pages. So a broken link in one gem's docs holds up the docs of them all. To find it before that, [check every pull request](check-your-docs.md#check-every-pull-request), and make this the last step of that workflow:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - name: Build the sites
        run: PATH="${RUNNER_TEMP}/rdoculous-x86_64-linux:${PATH}" bin/docs
```
<!-- SPDX-SnippetEnd -->

To GitHub Pages, the sites of all your gems are one, which [can be no larger than 1 GB](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits). `du -sh tmp/sites` prints their size. Each gem adds the docs of its versions, and [about 6.5 MB of scripts](../reference/site.md#folders). To make the sites smaller, [drop old releases](choose-versions.md#drop-old-releases).

### To another host

[Fetch the whole history with every tag](publish-your-docs.md#to-another-host), run `bin/docs`, and upload the contents of `tmp/sites`.

If you can replace one folder on the host, you don't have to build every site for each release. Build the site of the gem that you released, and upload the contents of `gems/shop-cart/tmp/site` to the folder `shop-cart` there.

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

Save a settings file in the gem's folder, and commit it. The script finds it. Until the gem's first release, its site has trunk alone.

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
