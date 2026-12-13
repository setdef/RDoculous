# How RDoculous is tested and released

This page is for people who change RDoculous's GitHub Actions workflows or its release. Each tool's documentation says what it does: [Cutter](https://github.com/setdef/Cutter)'s pages at the tag each workflow pins, Poka-Yoke Mutation's, Fledge's, and GitHub's. This page says how RDoculous fits them together, and why.

## Three workflows

- **Gate** (`gate.yml`) runs `bundle exec rake` on Linux for each push to trunk.
- **CI** (`ci.yml`) runs the gate on every platform a release ships an app for, builds and runs the app on each, runs Poka-Yoke Mutation, and ends with Cutter's release. Pushes that arrive while a run goes are tested together in the next run.
- **Build cop** (`build-cop.yml`) runs Cutter's build cop after Gate and CI.

Gate is separate from CI so that each push gets its own verdict within minutes, since GitHub ends a run only when its slowest job ends, and CI's app builds take minutes after the gate. That per-push verdict is also why `.config/cutter.yml` makes Gate the build cop's per-push workflow.

Poka-Yoke Mutation takes far longer than the gate, so it runs only in CI, and the release waits for it.

## Releases

Nobody tags or publishes by hand. Cutter releases a passing CI run on trunk when `CHANGELOG.md` lists something new under `## [Unreleased]`, so an entry there is a request to release. To land a change that shouldn't release yet, land it without its entry, or behind a flag. `.config/cutter.yml` lists the files that contain RDoculous's version, so that each app's `rdoculous --version` states the release.

RDoculous releases only `0.X.Y` versions. CI's job **Version is 0.X.Y** fails any run whose version isn't, such as a run for a `v1.0.0` tag that a person pushed, and so stops its release.

## Which platforms ship

A release ships an app only for a platform on which CI runs the gate, so every app passed its tests on the system it ships for. Each platform is a row of CI's `app` job, or, for Linux with musl, of its `app-musl` job, because Fledge builds an app only for the computer it runs on. To ship another platform, make `bin/setup` and the gate pass on a runner of it, then add its row.

`app-musl` runs the project's commands in an Alpine container, pinned by digest, so the tests run on the C library, packages, and Ruby that a user on Alpine has. The job starts that container itself and runs each step in it with `docker exec`, rather than declaring a `container:`, because GitHub's runner can't run JavaScript actions inside an Alpine container on arm64. The app then runs in a second, stock container with only git added, so an app that needs a package a stock Alpine lacks fails there.

## The workflow that projects call

`github-pages.yml` is a reusable workflow for projects that build their docs with RDoculous; no workflow of this repository calls it. [The how-to guide](../how-to/publish-to-github-pages.md) is for those projects' maintainers.

- **The caller's pin chooses the release.** The workflow installs the release whose tag points at the commit the caller pinned, since that commit is what tag, branch, and SHA pins share. A version file at that commit would contain the last release's version on any commit between releases, and building from source would run code no release shipped.
- **The app comes from the release's assets,** checked against `SHA256SUMS`, so the workflow needs nothing installed from the caller's project.
- **The build starts from the caller's default branch** whatever event started the run, because RDoculous labels the checkout `trunk`.

### Traps

- **A fix reaches a project only when its maintainers move their pin.**
- **Moving or renaming the file breaks every caller.**
- **The workflow installs the release's `x86_64-linux` archive,** so dropping that row from CI's `app` job, or renaming the archive or the folder inside it, breaks every caller. `test/gate/github_pages_install_test.rb` checks the names the workflow uses.

## Traps

- **Don't rename a job, or a matrix row's platform, while trunk is red.** The build cop judges a red batch by the names of the jobs that failed.
- **CI passes the `release` environment to Cutter only on trunk, `release/` branches, and version tags.** The environment's secrets include the key of the GitHub App that lets Cutter push changes to `.github/workflows/`, and GitHub won't start a job in that environment on the build cop's `bisect/` branches.
- **Never write a higher version into `version.rb` by hand.** Cutter would stop releasing until the changelog calls for a higher one.
- **A moved Alpine package breaks `app-musl` on every commit.** Alpine keeps only each package's newest version, so move the pin in `.config/alpine-packages`; reverting the commit that failed first changes nothing.
- **mise's version is in several places:** `version` in each mise-action step, the asset names and SHA-256s of `app-musl`'s rows, and the URL that `app-musl`'s "Start Alpine" step downloads mise from. Move them together.
- **Each lockfile, `build/Gemfile.lock` included, lists every platform CI builds on,** since CI installs with `BUNDLE_FROZEN`.
