# How RDoculous is tested and released

This page is for people who change RDoculous's GitHub Actions workflows or its release. RDoculous releases with [Cutter](https://github.com/setdef/Cutter)'s reusable workflows, and the page at the tag that each workflow pins says what a Cutter workflow does. This page says how RDoculous fits them together, and why.

## Three workflows

- **Gate** (`.github/workflows/gate.yml`) runs the gate, `bundle exec rake`, on Linux, once for each push to trunk. Each push gets a separate verdict within minutes.
- **CI** (`.github/workflows/ci.yml`) runs the gate on every platform a release ships an app for, builds the app on each, and runs each app from its archive. It also runs Poka-Yoke Mutation, on Linux alone, in a job of its own. Pushes that arrive while a run goes wait, and the next run tests all of them at once, so CI never falls behind. Its last job calls Cutter's release workflow, which waits for every other job, Poka-Yoke Mutation's included.
- **Build cop** (`.github/workflows/build-cop.yml`) calls Cutter's build cop when a run of Gate or CI on trunk ends. When a failed run's jobs fail again, the build cop reverts the commit that broke trunk. A red Gate run shows that commit, since each push has a run, so the build cop judges Gate first (`.config/cutter.yml` lists it as the per-push workflow). A red CI run tested a batch, which the build cop bisects.

Gate is a separate workflow, not a job in CI, because GitHub ends a run only when its slowest job ends, and each of CI's builds of an app takes minutes after the gate.

Poka-Yoke Mutation runs the tests once for each defect it puts into the code, so it takes far longer than the gate and stays out of it. Its job runs `bundle exec rake pym` and fails when the miss rate is over `andon` in `.config/pym/config.kdl`, which is 0, so the release waits until every defect it makes is rejected by a test. The job keeps the run's log, `reports/mutation/mutation.html`, as an artifact, whether it passes or fails. Its runs leave out the tests in `test/gate/`, which run no code of `lib/`.

## How a commit becomes a release

Nobody tags or publishes by hand. A CI run on trunk that passes releases its commit when `CHANGELOG.md` lists something under `## [Unreleased]` that the last release didn't:

1. Cutter works out the version from the changelog's entries, as its page "How Cutter picks a version" says.
2. When `lib/rdoculous/version.rb` and `Gemfile.lock` state another version, Cutter writes the release's version into them in a commit on trunk, `chore: write vX.Y.Z into the version files`, and starts CI there. That run releases. `.config/cutter.yml` lists the two files, so the apps that a release publishes, and `rdoculous --version` in them, state the release's version.
3. Cutter tags the commit, publishes the GitHub release with each platform's archive and a `SHA256SUMS`, and pushes `chore: record vX.Y.Z in the changelog`, which dates the release's entries.

So an entry under `## [Unreleased]` is a request to release. To land a change that shouldn't release yet, land it without its entry, or behind a flag.

### Only 0.X.Y, for now

RDoculous releases only `0.X.Y` versions. Cutter never picks 1.0.0 itself, and before 1.0.0 it raises the middle number for a breaking entry, so a run on trunk never makes a version outside `0.X.Y`. A person can still push a `v1.0.0` tag, and Cutter releases a pushed tag, so CI's job **Version is 0.X.Y** fails any run whose version isn't `0.X.Y`, and Cutter releases nothing from a run with a failed job.

## Which platforms ship

A release ships an app only for a platform on which CI runs the gate, so the tests of each app that ships have passed on the system it ships for. Fledge builds an app only for the computer it runs on, so each platform has a separate runner in CI's `app` job, or, for Linux with musl, its `app-musl` job, which runs `bin/setup`, the gate, and the build of the app in that order (the command is in [building-the-app.md](building-the-app.md)). The platforms are the rows of those jobs' matrices.

To ship another platform, make `bin/setup` and the gate pass on a runner of it, then add its row. A platform whose row is missing gets no app, and nothing else changes.

### Linux with musl

GitHub has no runner with musl, so `app-musl` runs the project's commands in an Alpine container, pinned by its image's digest, on GitHub's x86_64 and arm64 Ubuntu runners. The container runs on Ubuntu's kernel, so its tests run on the C library, the packages, and the Ruby a user of the app on Alpine has.

- **The runner runs the actions, and the container the commands.** GitHub's runner refuses to run a JavaScript action, such as `actions/checkout` or `actions/upload-artifact`, inside an Alpine container on an arm64 runner (actions/runner, `StepHost.cs`), so a `container:` job can't build `aarch64-linux-musl`. The job starts the container itself, with `docker run`, and each step after it is a `docker exec`, so the steps match `app`'s.
- **The container runs as the runner's user.** Files it writes into the checkout and its home are then the runner's, so `actions/cache` and `actions/upload-artifact` can read them, and git finds the checkout owned by the user that runs it. Only `apk` runs as root.
- **mise is its musl build,** from mise's release by the SHA-256 that its `SHA256SUMS` lists, at the version `app`'s mise-action installs. The tools and the gems are those that `mise.musl.toml` changes ([building-the-app.md](building-the-app.md), "The Ruby on musl"), cached in the container's home under a key that holds the SHA-256 of each file that lists them.
- **The app runs in a container of its own,** of the same image with git alone added, since a build reads a project with git. An app that needs a package a stock Alpine lacks fails there, as an app that reaches for a Ruby outside itself fails in `app`.

## The workflow that projects call

`.github/workflows/github-pages.yml` is a reusable workflow for the projects that RDoculous builds docs for, not a step of RDoculous's own release. No workflow of this repository calls it. A project calls it at a release's tag or commit, and [the how-to guide](../how-to/publish-to-github-pages.md) tells that project's maintainers how.

- **The pin chooses the release.** GitHub runs the workflow file at the commit the caller pinned, and the workflow installs the release whose tag points at that commit, found in `git ls-remote --tags` by `job.workflow_sha`. The commit is what tag, branch, and SHA pins share: a SHA pin has no tag in `job.workflow_ref` to read. Reading a version file at that commit would name the last release on any commit between releases, and building RDoculous from source there would take minutes and run code no release shipped.
- **The app comes from the release.** The workflow downloads the glibc Linux archive for x86_64 from the release's assets and checks it against `SHA256SUMS`, so it needs neither mise nor the tools of the caller's `mise.toml`.
- **The build starts from the default branch.** RDoculous labels the checkout `trunk`, so the workflow checks out the caller's default branch whatever event started the run. A run that a pushed tag starts would otherwise show that tag as trunk.
- **The deploy job sets the environment.** A job that calls a reusable workflow can't set `environment`, and `actions/deploy-pages` expects `github-pages`. `concurrency` uses a fixed group name, because `github.workflow` is the caller's there.

### Traps

- **A caller keeps the workflow it pinned.** A fix to the workflow reaches a project only when its maintainers move the pin.
- **Moving or renaming the file breaks every caller,** since GitHub doesn't follow a reusable workflow that moved.
- **The workflow depends on a release's assets.** Dropping the `x86_64-linux` row from CI's `app` job, or renaming its archive or the folder inside it, breaks every caller at its next run. `test/gate/github_pages_install_test.rb` runs the install and build steps against the names the workflow uses.

## Traps

- **Job names are what the build cop compares.** It judges a commit by the names of the jobs that failed, in the run that failed and in the runs it starts to bisect. Renaming a job, or a matrix row's platform, while trunk is red can make it misjudge that batch.
- **A commit that changes a workflow file needs the GitHub App to be reverted.** GitHub refuses a run's token any push that changes `.github/workflows/`, so the build cop and the release job use the token of Cutter's App there. The App's key is a secret of the repository's `release` environment, which only runs for trunk, `release/` branches, and version tags may use. That is why CI's release job passes the environment to Cutter only on those refs: GitHub would otherwise refuse to start the job in a run on one of the build cop's `bisect/` branches.
- **Never write a higher version into `version.rb` by hand.** Cutter never lowers a version, so it stops releasing until the changelog calls for a higher one than the file states.
- **Gems are cached with Ruby.** `bin/setup` installs the bundle into the Ruby that mise installs, so the cache of mise's folder holds the gems too. Its key holds the SHA-256 of `Gemfile.lock` and `build/Gemfile.lock`, so a changed lockfile starts a new cache instead of reusing one that lacks its gems.
- **Alpine drops a package's old version.** An Alpine branch keeps only the newest version of each package, so once it moves one that `.config/alpine-packages` pins to a new version, `app-musl` fails at its first step on every commit, whatever the commit changed. Move the pin; reverting the commit that ran first changes nothing.
- **mise's version is in three places:** `version` in each mise-action step, and the asset names and SHA-256s of `app-musl`'s rows. Move them together.
- **Every runner installs exactly what the lockfiles lock.** `BUNDLE_FROZEN` makes Bundler fail where it would otherwise rewrite a lockfile. A lockfile needs every platform CI builds on in its `PLATFORMS` section, `build/Gemfile.lock` included.
