<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to check your docs before you publish them

[A build fails when a link in your docs is broken](fix-a-build-that-stops.md#links-to--which-leads-nowhere), in any version. Find out on your computer or in a pull request, and the docs of your next release won't have to wait for a fix.

## Look at the site on your computer

1. Commit your change. RDoculous builds the last commit, so an uncommitted change isn't on the site.
2. Build the site:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   rdoculous build
   ```
   <!-- SPDX-SnippetEnd -->

3. Open `tmp/site/index.html` in a browser.

If your docs have Mermaid diagrams, serve the folder with a web server instead, since [browsers don't draw them from files on disk](../reference/markdown.md#where-a-page-differs-from-github). Any server works. With Python installed, this one serves the site at <http://localhost:8000>:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
python3 -m http.server --directory tmp/site
```
<!-- SPDX-SnippetEnd -->

Add `tmp/` to your `.gitignore`, or choose another folder with [`--output`](../reference/command.md#-o---output-dir).

If you're still writing, you don't have to keep a commit for each try: commit once, and use `git commit --amend` before each build.

## Check every pull request

Have CI build the site and throw it away. This is a GitHub Actions workflow, `.github/workflows/check-docs.yml`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Check the docs

on:
  pull_request:

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-latest
    env:
      # Keep this the version that you publish with.
      RDOCULOUS: https://github.com/setdef/RDoculous/releases/download/v0.17.3
    steps:
      - uses: actions/checkout@v7
        with:
          # RDoculous builds each release from its tag.
          fetch-depth: 0
      - name: Install RDoculous
        working-directory: ${{ runner.temp }}
        run: |
          curl --fail --location --remote-name-all "${RDOCULOUS}/rdoculous-x86_64-linux.tar.gz" "${RDOCULOUS}/SHA256SUMS"
          sha256sum --check --ignore-missing SHA256SUMS
          tar -xzf rdoculous-x86_64-linux.tar.gz
      - name: Build the site
        run: '"${RUNNER_TEMP}/rdoculous-x86_64-linux/rdoculous" build --output "${RUNNER_TEMP}/site"'
```
<!-- SPDX-SnippetEnd -->

If [your project's `Gemfile` has RDoculous](install-rdoculous.md#in-your-projects-gemfile), you don't need this workflow. In a job that installs your bundle, such as the one that runs your tests, give `actions/checkout` the same `fetch-depth: 0`, and add a step after the bundle's:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
- name: Build the site
  run: bundle exec rdoculous build --output "${RUNNER_TEMP}/site"
```
<!-- SPDX-SnippetEnd -->

If your repository [holds several gems](document-several-gems.md), either one builds the site of each, and shows what's wrong with any of them.

In another CI service, do the same three things: fetch every tag and the whole history, install RDoculous, and run `rdoculous build`.

> [!WARNING]
> Many CI services fetch only the latest commit. RDoculous then builds [a site without your releases](fix-a-build-that-stops.md#when-the-build-works-but-the-site-is-wrong), and the build passes. On GitHub Actions, `fetch-depth: 0` prevents that.

## Check before each push

To hear of a broken link sooner, build in a `pre-push` hook. A `pre-commit` hook runs too early: the commit isn't there yet, so RDoculous would build the one before it.

Save this as `.git/hooks/pre-push`, and make the file executable:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
#!/bin/sh
exec rdoculous build
```
<!-- SPDX-SnippetEnd -->

With RDoculous in your `Gemfile`, write `exec bundle exec rdoculous build`.

## What a build doesn't check

- **Links to other sites.** RDoculous never sends a request to check one.
- **Whether you meant a link.** RDoc makes links of code such as `row[i]` in a comment. A build [passes over such text](fix-a-build-that-stops.md#what-counts-as-a-link).
- **Whether every class has a comment.** A build [prints how many don't](../reference/command.md#output), and passes. `rdoc --coverage-report` lists them.
- **How the pages look.** [After you update RDoculous](../explanation/which-rdoc.md#what-it-means-for-you), or change the theme or your style sheet, look at a few pages yourself.
