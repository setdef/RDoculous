<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to publish your docs

`rdoculous build` writes a folder of static files, so any web host can serve your docs. On GitHub Pages, RDoculous has a workflow that builds the site and publishes it. On any other host, you run the same build and upload the folder.

Build the site [on your computer](check-your-docs.md) first, so that you publish one that works.

## To GitHub Pages

If your repository holds several gems, [write the settings for them](document-several-gems.md) first. The workflow then publishes a site for each, and a list of them.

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
       tags: ["v*"]
     workflow_dispatch:

   permissions: {}

   jobs:
     docs:
       uses: setdef/RDoculous/.github/workflows/github-pages.yml@v0.17.3
       permissions:
         contents: read
         pages: write
         id-token: write
   ```
   <!-- SPDX-SnippetEnd -->

   Change `main` if your default branch has another name, and `v0.17.3` to [the latest release of RDoculous](https://github.com/setdef/RDoculous/releases/latest). If your settings give [other `tags`](../reference/settings.md#tags), write them in place of `"v*"`.

3. Commit the file and push it. When the run ends, its page has the address of your site.

The workflow builds every version each time, from your default branch and your release tags. [It reads the same `.config/rdoculous/config.kdl`](../reference/settings.md) as a build on your computer.

### Choose when to publish

- **On each push and each release,** as here: trunk's docs are always up to date.
- **Only on a release:** delete the `branches` line. A fix to your docs then waits for the next release.
- **After your release job:** when a workflow makes your releases, put the `docs` job in it, with `needs:` and the name of the release job. GitHub doesn't start a workflow for a tag that another workflow pushed with its `GITHUB_TOKEN`.

If GitHub refuses to deploy a tag, the `github-pages` environment allows only your default branch. Open **Settings**, then **Environments**, then **github-pages**, and add a rule for tags that match `v*`, or the form of your release tags.

### Choose the version of RDoculous

The part after `@` is the release of RDoculous that builds your site, so [a new RDoculous reaches your site only when you change it](../explanation/which-rdoc.md#what-it-means-for-you). Give a release: a tag such as `v0.17.3`, or the commit of one. With a branch such as `trunk`, the workflow stops.

The workflow doesn't read your `Gemfile` or `mise.toml`. If RDoculous is in one of them, give the same version in both places, and change them together. Then the site that you publish looks like the one that you checked.

A commit can't be moved, and a tag can. To pin the commit, get its ID from the line that ends with `^{}`, or from the only line:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git ls-remote https://github.com/setdef/RDoculous "refs/tags/v0.17.3*"
```
<!-- SPDX-SnippetEnd -->

Then write the ID after `@`, with the version in a comment, so that you and your update tool can read it.

## To another host

In your CI service or on your computer:

1. Fetch the whole history, with every tag. A shallow clone lacks your releases, and RDoculous builds a site without them.
2. [Install RDoculous](install-rdoculous.md), at a version that you choose.
3. Build into a folder that doesn't exist yet, so that [nothing from an older site is left in it](../reference/site.md#the-output-folder):

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   rdoculous build --output public
   ```
   <!-- SPDX-SnippetEnd -->

4. Upload the contents of `public`.

Build the site that you publish on Linux, as CI services do. The disks of macOS and Windows usually ignore case, and [a site built there can lose pages](../reference/site.md#disks-that-ignore-case) on a server.

The site works at any address, in a folder of a larger site too, because the links between its pages are relative.

## When your docs are at two addresses

You might publish to GitHub Pages and to your website. Search engines then find every page twice. [Tell them which copy to show](../reference/settings.md#canonical-root), with this line in `.config/rdoculous/config.kdl`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
canonical-root "https://example.com/docs/"
```
<!-- SPDX-SnippetEnd -->

Publish both copies from builds with this setting. Each page then gives its address on the site that you chose. If you have [a template for the front page](replace-the-front-page.md), write that link in it yourself.
