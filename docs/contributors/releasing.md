# How RDoculous is tested and released

This page is for people who change RDoculous's GitHub Actions workflows or its release. Each tool's documentation says what it does: [Cutter](https://github.com/setdef/Cutter)'s pages at the tag each workflow pins, Poka-Yoke Mutation's, Fledge's, and GitHub's. This page says how RDoculous fits them together, and why.

## Three workflows

- **Gate** (`gate.yml`) runs `bundle exec rake` on Linux for each push to trunk.
- **CI** (`ci.yml`) runs the gate on every platform a release ships an app for, builds and runs the app on each, runs Poka-Yoke Mutation, and ends with Cutter's release and, after a release, RDoculous's docs site. Pushes that arrive while a run goes are tested together in the next run.
- **Build cop** (`build-cop.yml`) runs Cutter's build cop after Gate and CI.

Gate is separate from CI so that each push gets its own verdict within minutes, since GitHub ends a run only when its slowest job ends, and CI's app builds take minutes after the gate. That per-push verdict is also why Gate is the build cop's per-push workflow in `.config/cutter.yml`.

Poka-Yoke Mutation takes far longer than the gate, so it runs only in CI, and the release waits for it.

### Shards of Poka-Yoke Mutation

CI splits Poka-Yoke Mutation's scope into shards, and runs each in a job of its own, at once. The split is there because pym 0.2.0 can't verify the whole scope within the job's 60 minutes ([setdef/PokaYokeMutation#170](https://github.com/setdef/PokaYokeMutation/issues/170)). Once a release of pym that can is in `mise.toml`, go back to one job that runs `rake pym`, and delete this section, `tasks/pym/`, and `test/gate/pym_shard_test.rb`. `rake "pym[2,4]"` verifies the second of four shards, and `rake pym` verifies the whole scope. These choices shape the split:

- **Shards, not more processes, or stored results.** pym already starts one process for each of a runner's processors, and more processes than processors only slow each red rabbit toward its time limit. pym's stored results hold only while no file in scope changes, so most pushes would run every red rabbit anyway.
- **Each shard is a set of files.** A file's shard comes from a CRC-32 of its path, so a new file leaves every other file in its shard, and each shard's time changes only with its own files. The split doesn't read measured times, so it can't go stale, and the shards' times can differ by a quarter or more.
- **The shards' jobs together pass only what one verification would.** A miss fails its shard's job, since `andon` is 0. With a higher `andon`, each shard would have to stay at or below it, which is as strict as one verification or stricter, because the whole scope's miss rate is an average of the shards'.
- **Every shard repeats the setup and the green rabbit test,** about a minute of tests and a few of setup, so splitting further saves less each time.

#### Traps

- **`test/gate/pym_shard_test.rb` checks that CI runs every shard,** numbered from 1, and that `PymShard::SCOPE` is the `scope` in `.config/pym/config.kdl`. A shard missing from the list would leave its files unverified.
- **A shard's job name holds its number,** so adding a shard adds a name. Add one only while trunk is green, for the reason in the traps at the end of this page.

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

RDoculous's site, at <https://setdef.github.io/RDoculous/>, is built after each release from trunk, as every project's is: by the release just published. `.config/rdoculous/config.kdl` holds the site's settings. CI's `docs` job says in its comments why it is a job of CI, why it calls the workflow by its path, and when it runs.

When the **Docs site** job fails, CI's next job, **Docs site issue**, opens an issue with a link to the run, or comments on the one still open, and closes it once a later attempt or release publishes the site. CI files this issue because the build cop can't put such a failure right. The build cop runs the failed job again, but no revert unpublishes a release, and the job doesn't run on the build cop's `bisect/` branches. When the job fails again, the build cop usually reports the version commit, which it never reverts, in an issue of its own, and Cutter closes that issue once a newer run on trunk passes, whether or not the site was published.

To publish the site again, put the cause right, then run only the failed run's Docs site job again, as the job's comments say.

### Traps

- **The settings come from trunk's tip, and the app from the release.** The workflow checks out trunk's tip, which is newer than the released commit when pushes land during the run, and the release's app stops on a setting it doesn't have. Change `.config/rdoculous/config.kdl` to use a setting only after a release has that setting.
- **Each deploy builds every version's docs with the release just published,** so a release whose link check finds a link that leads nowhere in an older version's docs fails the job. A release can't change, so leave that file out with `exclude` in `.config/rdoculous/config.kdl`.
- **Running an older release's Docs site job again replaces the site with that release's build,** since GitHub runs it with the workflow from the run's first attempt. Once a newer release exists, run the newest release's job again instead.
- **The Docs site issue job finds its issue by the hidden line its body starts with,** and by its author, `github-actions[bot]`. Keep the line when you edit the issue, or the next failure opens another.

## Traps

- **Don't rename a job, or a matrix row's platform, while trunk is red.** The build cop judges a red batch by the names of the jobs that failed.
- **CI passes the `release` environment to Cutter only on trunk, `release/` branches, and version tags.** The environment's secrets include the key of the GitHub App that lets Cutter push changes to `.github/workflows/`, and GitHub won't start a job in that environment on the build cop's `bisect/` branches.
- **Never write a higher version into `version.rb` by hand.** Cutter would stop releasing until the changelog calls for a higher one.
- **mise's version is in several places:** the `version` of each mise-action step, in `gate.yml` and in `ci.yml`, and in `ci.yml`'s `app` job, the URL that the "Start manylinux" step downloads mise from and each Linux row's `mise` archive and its `mise-sha256`. Move them together.
- **Each lockfile, `build/Gemfile.lock` included, lists every platform CI builds on,** since CI installs with `BUNDLE_FROZEN`.
- **Poka-Yoke Mutation's version is in `mise.toml`,** where each platform's gem has its URL and the SHA-256 that the release's `SHA256SUMS` lists. mise downloads the gem, `bin/setup` installs the gem with the project's Ruby, and `rake pym` runs `pym` by name. To move to a later release, change the version, each URL, and each SHA-256 together, and read the release's changelog for options that `.config/pym/config.kdl` uses.
