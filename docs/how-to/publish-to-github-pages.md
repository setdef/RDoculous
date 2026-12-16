# Publish your docs site to GitHub Pages

RDoculous publishes a GitHub Actions workflow that builds your project's docs site and deploys it to your repository's GitHub Pages. You call it from a workflow in your repository, pinned to a release of RDoculous. GitHub runs the workflow as it is at that release, and the workflow installs that release of RDoculous to build your site.

## Before you start

- Your project's repository is on GitHub, and its Actions settings allow actions and reusable workflows from other repositories.
- Your site has a section for your default branch, `trunk/`, and a section for each minor version of your project, such as `v1.2/`, which RDoculous builds from the tag of that minor version's highest release, such as `v1.2.3`. A release is a tag of `v` followed by a version as RubyGems writes one, such as `v1.2.3`, `v1.2.3.4`, or the prerelease `v1.3.0.rc1`, and RDoculous orders releases as RubyGems orders versions, so a minor version that has only prereleases has its highest prerelease's docs until you tag its release. Your site also has a section `latest/`, which holds the docs of the highest release that isn't a prerelease, as `gem install` without `--prerelease` chooses a version, or your default branch's docs when your project has no such release, so your website and README can link to `latest/` and never need a new link when you release. With `root trunk` in your settings, your default branch's docs are at the site's root, and the site has no `trunk/` section. With `root latest`, the docs that `latest/` would hold are at the site's root, and the site has no `latest/` section.
- Settings for the site go in `.config/rdoculous/config.kdl`, as for a build on your computer. The workflow doesn't need a secret, or any setting beyond those.

## Turn on Pages for GitHub Actions

Do this once for each repository:

1. On GitHub, open your repository's **Settings**, then **Pages**.
2. Under "Build and deployment", under "Source", select **GitHub Actions**.

The workflow can't turn Pages on: `actions/configure-pages` needs a token other than the run's `GITHUB_TOKEN` to do that, and the workflow uses only `GITHUB_TOKEN`.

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

Set the permissions on the `docs` job: a called workflow gets only the permissions its calling job gives it, and `permissions: {}` at the top gives it none. Each job of RDoculous's workflow asks for only what it needs of them:

| Permission | Job | What it's for |
| - | - | - |
| `contents: read` | Build the site | Checking out your repository |
| `pages: write` | Publish the site | Deploying to Pages |
| `id-token: write` | Publish the site | Proving to Pages which run deploys |

### What each run builds

Each run checks out your default branch, with every tag, whatever event started it, and builds the site from that checkout: your default branch as `trunk/`, or at the site's root with `root trunk`, and each minor version from the tag of its highest release. So a run that a pushed tag starts builds the same site as a push to your default branch would, including the release that the tag marks.

GitHub runs one of these runs at a time in your repository. A run that starts while another runs waits for it, and a newer run takes the place of one that waits, so the last run to publish is the newest.

## Allow tags to deploy

GitHub creates an environment named `github-pages` for Pages, and the workflow's "Publish the site" job deploys in it. When the environment's "Deployment branches and tags" is set to **Selected branches and tags**, GitHub lets a run deploy only when the run's branch or tag matches one of the rules, and a run that a pushed tag starts runs on that tag. To let releases publish the site:

1. Open your repository's **Settings**, then **Environments**, then **github-pages**.
2. Under "Deployment branches and tags", click **Add deployment branch or tag rule**.
3. Choose **Tag** as the ref type, enter `v*` as the name pattern, and add the rule.

Keep the rule that matches your default branch. When the setting is **No restriction**, any run may deploy, and you can skip these steps.

## Move to a newer RDoculous

Change `vX.Y.Z` in your calling workflow to the newer release. The next run installs that release of RDoculous and runs the workflow as it is at that release, so the RDoculous that builds your site changes only when you change the pin.

To pin by commit instead of by tag, as many projects pin every action, give the SHA of the commit that the release's tag points at, and keep the version in a comment:

```yaml
    uses: setdef/RDoculous/.github/workflows/github-pages.yml@0123456789abcdef0123456789abcdef01234567 # vX.Y.Z
```

The workflow installs the release whose tag points at the commit you pinned. When no release's tag points at that commit, as is usual for a branch's newest commit, the step "Find the release of RDoculous that the caller pinned" fails with the error "Not a release of RDoculous", and the run stops.

## What the workflow doesn't do

- It doesn't publish a preview of a pull request. Pages has one site for each repository, and every run deploys to it, so leave `pull_request` out of your calling workflow's `on`.
- It doesn't set up a custom domain. Set one in your repository's Pages settings, as for any Pages site.
- It doesn't install your project's gems. The only code of your project that RDoculous runs is the Ruby in the ERB template at the path of a `version-index` setting. RDoculous reads each version's files from git, as `rdoculous build` does on your computer ([the command-line reference](../reference/cli.md)).
