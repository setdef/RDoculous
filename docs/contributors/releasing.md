# How RDoculous is tested and released

This page is for people who change RDoculous's GitHub Actions workflows or its release. Each tool's documentation says what it does: [Cutter](https://github.com/setdef/Cutter)'s pages at the tag each workflow pins, Poka-Yoke Mutation's, Fledge's, and GitHub's. This page says how RDoculous fits them together, and why.

## Three workflows

- **Gate** (`gate.yml`) runs `bundle exec rake` on Linux for each push to trunk.
- **CI** (`ci.yml`) runs the gate on every platform a release ships an app for, builds and runs the app on each, runs Poka-Yoke Mutation, and ends with Cutter's release and, after a release, RDoculous's docs site. Pushes that arrive while a run goes are tested together in the next run.
- **Build cop** (`build-cop.yml`) runs Cutter's build cop after Gate and CI.

Gate is separate from CI so that each push gets its own verdict within minutes, since GitHub ends a run only when its slowest job ends, and CI's app builds take minutes after the gate. That per-push verdict is also why Gate is the build cop's per-push workflow in `.config/cutter.yml`.

Poka-Yoke Mutation takes far longer than the gate, so it runs only in CI, and the release waits for it.

## Releases

Nobody tags or publishes by hand. Cutter releases a passing CI run on trunk when `CHANGELOG.md` lists something new under `## [Unreleased]`, so an entry there is a request to release. To land a change that shouldn't release yet, land it without its entry, or behind a flag. `.config/cutter.yml` lists the files that contain RDoculous's version, so that each app's `rdoculous --version` states the release.

RDoculous releases only `0.X.Y` versions. CI's job **Version is 0.X.Y** fails any run whose version isn't, such as a run for a `v1.0.0` tag that a person pushed, and so stops its release.

## Which platforms ship

A release ships an app only for a platform on which CI runs the gate, so every app passed its tests on the system it ships for. Each platform is a row of CI's `app` job, because Fledge builds an app only for the computer it runs on. To ship another platform, make `bin/setup` and the gate pass on a runner of it, then add its row.

## The workflow that projects call

`github-pages.yml` is a reusable workflow for projects that build their docs with RDoculous. CI calls it too, for [RDoculous's docs site](#rdoculouss-docs-site).

- **The caller's pin chooses the release.** The workflow installs the release whose tag points at the commit the caller pinned, since that commit is what tag, branch, and SHA pins share. A version file at that commit would contain the last release's version on any commit between releases, and building from source would run code no release shipped.
- **The app comes from the release's assets,** checked against `SHA256SUMS`, so the workflow needs nothing installed from the caller's project.
- **The build starts from the caller's default branch** whatever event started the run, because RDoculous labels the checkout `trunk`.

### Traps

- **A fix reaches a project only when its maintainers move their pin.**
- **Moving or renaming the file breaks every caller.**
- **The workflow installs the release's `x86_64-linux` archive,** so dropping that row from CI's `app` job, or renaming the archive or the folder inside it, breaks every caller. `test/gate/github_pages_install_test.rb` checks the names the workflow uses.

## RDoculous's docs site

RDoculous's site, at <https://setdef.github.io/RDoculous/>, is built after each release from trunk, as every project's is: by the release just published. `.config/rdoculous/config.kdl` holds the site's settings.

- **CI calls the workflow by its path, which pins the release.** GitHub takes a workflow that a job calls by its path from the caller's commit, so the workflow looks for the tag on the commit that the CI run tested, which is the commit Cutter tags when it releases. A pin by tag or branch can't follow the release: GitHub reads a `uses:` line without expressions, and a branch's tip when the run starts may be a newer commit than the one released.
- **The docs build is a job of CI, not a workflow of its own.** Cutter tags and publishes with the run's token, and GitHub doesn't start a workflow for a tag or a release made with that token, so a workflow that runs on a pushed tag or a published release would never run. A workflow that a `workflow_run` event starts runs from the last commit on the default branch, and a `./` call takes its workflow from the caller's commit, so that workflow would call `github-pages.yml` at trunk's tip, which may be newer than the commit Cutter tagged.
- **Only a release from trunk deploys.** The repository's settings let only trunk deploy to the `github-pages` environment. A release from a `release/X.Y` branch is older than trunk's newest, and would replace the site with one built by an older RDoculous. A release of a tag that a person pushed doesn't deploy either; the next release from trunk does.
- **The site leaves out what only contributors read,** such as the reference of `lib/` and `sig/`. RDoculous ships as an app, so no reader calls its classes, and `sig/external` holds the signatures of other projects' gems.

### Traps

- **A failed deploy turns CI red.** A job that calls a reusable workflow can't set `continue-on-error`. The build cop runs the job again, and when it fails again, judges the run's commits. It never reverts a version commit, the commit a release's run usually tests alone, and reports it instead. In a run that tested several commits it bisects, and the job doesn't run on its `bisect/` branches, where Cutter publishes nothing.
- **Run only the failed job again.** Run again as a whole, CI's release job finds its release published, so its `published` output is `false` and the Docs site job is skipped.
- **The settings come from trunk's tip, and the app from the release.** The workflow checks out trunk's tip, which is newer than the released commit when pushes land during the run, and the release's app stops on a setting it doesn't have. Change `.config/rdoculous/config.kdl` to use a setting only after a release has that setting.
- **Each deploy builds every version's docs with the release just published,** so a release whose link check finds a link that leads nowhere in an older version's docs fails the job. A release can't change, so leave that file out with `exclude` in `.config/rdoculous/config.kdl`.

## Traps

- **Don't rename a job, or a matrix row's platform, while trunk is red.** The build cop judges a red batch by the names of the jobs that failed.
- **CI passes the `release` environment to Cutter only on trunk, `release/` branches, and version tags.** The environment's secrets include the key of the GitHub App that lets Cutter push changes to `.github/workflows/`, and GitHub won't start a job in that environment on the build cop's `bisect/` branches.
- **Never write a higher version into `version.rb` by hand.** Cutter would stop releasing until the changelog calls for a higher one.
- **mise's version is in several places:** the `version` of each mise-action step, in `gate.yml` and in `ci.yml`, and in `ci.yml`'s `app` job, the URL that the "Start manylinux" step downloads mise from and each Linux row's `mise` archive and its `mise-sha256`. Move them together.
- **Each lockfile, `build/Gemfile.lock` included, lists every platform CI builds on,** since CI installs with `BUNDLE_FROZEN`.
- **Poka-Yoke Mutation's version is in `mise.toml`,** where each platform's gem has its URL and the SHA-256 that the release's `SHA256SUMS` lists. mise downloads the gem, `bin/setup` installs the gem with the project's Ruby, and `rake pym` runs `pym` by name. To move to a later release, change the version, each URL, and each SHA-256 together, and read the release's changelog for options that `.config/pym/config.kdl` uses.
