# Publish your docs site to GitHub Pages

Each release of RDoculous carries a GitHub Actions workflow that builds your project's docs site with that release and publishes it to your repository's GitHub Pages. You call it from a workflow in your repository, pinned to a release of RDoculous, and that one pin chooses both the workflow and the RDoculous it runs.

## Before you start

- Your project's repository is on GitHub, and its Actions settings allow actions and reusable workflows from other repositories.
- RDoculous builds a page for each release of your project from its `vMAJOR.MINOR.PATCH` tag, such as `v1.2.3`. A project with no such tag gets a site of its default branch alone.
- Settings for the site go in `.config/rdoculous/config.kdl`, as for a build on your computer. The workflow doesn't need a secret, or any setting beyond those.

## Turn on Pages for GitHub Actions

Do this once for each repository:

1. On GitHub, open your repository's **Settings**, then **Pages**.
2. Under "Build and deployment", under "Source", select **GitHub Actions**.

The workflow can't turn Pages on: GitHub's `actions/configure-pages` needs a token other than the run's `GITHUB_TOKEN` to do that, and the workflow uses only `GITHUB_TOKEN`.

## Add the calling workflow

Copy this file into your repository as `.github/workflows/docs.yml`. Replace `main` with the name of your default branch, and `vX.Y.Z` with a release of RDoculous from [its releases](https://github.com/setdef/RDoculous/releases):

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
    name: Docs
    uses: setdef/RDoculous/.github/workflows/github-pages.yml@vX.Y.Z
    permissions:
      contents: read
      pages: write
      id-token: write
```

Push it to your default branch. GitHub then runs the workflow on each push to the default branch, on each pushed tag that starts with `v`, and when you start it from your repository's **Actions** tab. Each run builds the site and publishes it at your repository's Pages address, which the run's "Publish the site" job links to.

The `docs` job grants the permissions, because a called workflow gets only the permissions its calling job gives it, and with `permissions: {}` at the top that is nothing. Each job of RDoculous's workflow takes only what it needs of them:

| Permission | Job | What it's for |
| - | - | - |
| `contents: read` | Build the site | Checking out your repository |
| `pages: write` | Publish the site | Deploying to Pages |
| `id-token: write` | Publish the site | Proving to Pages which run deploys |

### What each run builds

Each run checks out your default branch, with every tag, whatever event started it, and builds the site from that checkout: your default branch as `trunk/`, and each release from its tag. So a run that a pushed tag starts builds the same site as a push to your default branch would, with the release that the tag marks in it.

GitHub runs one of these runs at a time in your repository. A run that starts while another runs waits for it, and a newer run takes the place of one that waits, so the last run to publish is the newest.

## Allow tags to deploy

GitHub creates an environment named `github-pages` for Pages, and the workflow's "Publish the site" job deploys in it. When the environment's "Deployment branches and tags" is set to **Selected branches and tags**, GitHub deploys only from a run whose branch or tag matches one of its rules, and a run that a pushed tag starts has the tag's. To let releases publish the site:

1. Open your repository's **Settings**, then **Environments**, then **github-pages**.
2. Under "Deployment branches and tags", click **Add deployment branch or tag rule**.
3. Choose **Tag** as the ref type, enter `v*` as the name pattern, and add the rule.

Keep the rule that matches your default branch. When the setting is **No restriction**, any run may deploy, and you can skip these steps.

## Move to a newer RDoculous

Change `vX.Y.Z` in your calling workflow to the newer release. The next run uses that release's workflow and installs that release of RDoculous, so your site changes only when you move the pin.

To pin by commit instead of by tag, as many projects pin every action, give the SHA of the commit that the release's tag points at, and keep the version in a comment:

```yaml
    uses: setdef/RDoculous/.github/workflows/github-pages.yml@0123456789abcdef0123456789abcdef01234567 # vX.Y.Z
```

The workflow finds the release by that commit. A pin of a commit that no release's tag points at, such as a branch's newest commit usually is, fails the run with the error "Not a release of RDoculous".

## What the workflow doesn't do

- It doesn't publish a preview of a pull request. Pages has one site for each repository, and every run deploys to it, so leave `pull_request` out of your calling workflow's `on`.
- It doesn't set up a custom domain. Set one in your repository's Pages settings, as for any Pages site.
- It doesn't run your project's code or install its gems. RDoculous reads each version's files from git, as `rdoculous build` does on your computer ([the command-line reference](../reference/cli.md)).
