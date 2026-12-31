<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How RDoculous is tested and released

This page is for people who change RDoculous's GitHub Actions workflows or its release. Each tool's documentation says what it does: [Cutter](https://github.com/setdef/Cutter)'s pages, Poka-Yoke Mutation's, Fledge's, and GitHub's. This page says how RDoculous fits them together, and why.

## Three workflows

- **Gate** (`gate.yml`) runs the gate on Linux, once for each push to trunk.
- **CI** (`ci.yml`) runs the gate on Linux and Windows, and builds the app for each platform and runs all but the macOS one. Then it releases, and starts the workflow that publishes [RDoculous's docs site](#rdoculouss-docs-site). Pushes that arrive during a run are tested together in the next one.
- **Build cop** (`build-cop.yml`), which is Cutter's, finds and reverts the commit that broke trunk, or a `release/` branch, after either of the others fails.

Gate is separate from CI so that each push has a verdict within minutes. GitHub ends a run only when its slowest job ends, and CI's app builds take minutes after the gate. The build cop needs that verdict too, since a red CI run can cover several commits.

Poka-Yoke Mutation takes far longer than the gate, so it runs in none of the three, but [once a week](#the-weekly-run-of-poka-yoke-mutation).

### Tiers of the gate

`bin/setup` installs two hooks. Before each commit and again before each push, git runs the gate's fast tier, `rake gate:fast`: the static checks and the unit tests. After the push, the Gate workflow runs the whole gate, `rake`. Nobody can push more often than the hooks let them, so the fast tier has to take under a minute.

- **git doesn't run the commit hook for a rebase,** so the push has a hook too. It also finds two commits that each passed the commit hook and fail the fast tier together.
- **The push hook runs the fast tier and nothing longer,** so that nobody waits for the rest of the gate. A commit that fails the rest, such as one that breaks an integration test, reaches trunk. The Gate workflow finds it within minutes, and the build cop reverts it.
- **The push hook doesn't run the integration tests that a push affects.** SimpleCov's `affected` command can choose them, from a recording of the lines that each test runs. It chooses every test when a file that the recording lacks has changed, such as a signature, a page of the docs, or a file that the push adds. So the hook would run every test for most pushes: that is so for 233 of the 245 commits that changed code among the last 300 (checked 2026-12-27).
- **Eight processes share the whole gate's tests,** which would take longer than a minute in one. The whole gate takes about 40 seconds on Linux with four processors, and took four and a half minutes on a Windows computer with 16 cores (checked 2026-12-27).
- **pre-commit reads `.pre-commit-config.yaml` from your checkout each time,** so a change to that file reaches the hooks that you already have. `bin/setup` installs a hook that you lack, and leaves as it is one that pre-commit didn't write.
- **Both hooks check the files of your checkout,** with the changes that you haven't staged set aside until the hook ends. So push the commit that you have checked out, and don't edit files while a hook runs.
- **The checks take the project's files from git,** as `tasks/project_files.rb` lists them: those that git tracks, and those it would add. A check that read a whole folder would fail for a file that git ignores. It would also fail only some runs for a file that another check writes meanwhile, as RubyCritic writes its report. `reuse lint` can't be given a list, and `reuse lint-file` takes one but doesn't look for unused licenses, so `rake reuse:lint` lints a copy of the files. RDoculous itself loads every `.rb` file in `lib/`, so one that git ignores there can still fail a test.
- **RubyCritic, rbs, and parallel_test run in the rake process,** as Flog, Flay, and Reek do. Each takes the names of the files, and Windows refuses a command line that long with "The command line is too long" (checked 2026-12-29 on x64 Windows).
- **A test's tier comes from its folder.** A test directly in `test/` never uses a file, a process, a thread, or a socket, and only those tests are in the fast tier. `test/integration/` has the rest of the tests of `lib/`, and `test/gate/` has the tests of the project's tools. A list of the slow tests would need an edit for each new one, and a mark inside a test can be read only after Ruby has loaded every test.
- **The folders divide the tests by what they use, not by how long they take.** A time limit would put one test in different tiers on different computers. So a test that writes one file in a millisecond is out of the fast tier too.
- **A test in the wrong folder fails the fast tier,** which refuses it the calls that use files, processes, threads, and sockets. In any other run it would pass, and nobody would learn that it slows the hooks.
- **The coverage floor is outside the fast tier,** since only a run of every test can meet it. Both hooks pass a commit that leaves a line of `lib/` untested, and the Gate workflow fails it.
- **So is the build of RDoculous's site,** `rake site`. A broken link in a doc comment also passes both hooks.

## Releases

RDoculous releases as [Cutter's documentation](https://github.com/setdef/Cutter/blob/trunk/docs/README.md) says, and Cutter's guides hold here as they stand:

- [Release a version](https://github.com/setdef/Cutter/blob/trunk/docs/how-to/release.md)
- [Stop a release](https://github.com/setdef/Cutter/blob/trunk/docs/how-to/stop-a-release.md)
- [Release a fix for an older version](https://github.com/setdef/Cutter/blob/trunk/docs/how-to/patch-release.md)
- [What to do when trunk is red](https://github.com/setdef/Cutter/blob/trunk/docs/how-to/build-cop.md)
- [Release 1.0.0](https://github.com/setdef/Cutter/blob/trunk/docs/how-to/release-1.0.md)

The rest of this section is about what Cutter's pages can't know of RDoculous.

### What a release has

A release has RDoculous's app for Linux and Windows, each on x86_64 and ARM64, and for macOS on ARM64. Each app is there as an archive and as [a gem](building-the-app.md#the-gems), and one more gem is for the systems that have no app. Cutter pushes the gems to RubyGems.org, and every release publishes [the docs site](#rdoculouss-docs-site).

CI runs the gate on Linux and Windows before it builds their apps, so the code of each of those apps passed its tests on the system it ships for. Only [the weekly run](#the-weekly-run-on-macos) tests RDoculous on a Mac.

To ship another platform, make `bin/setup` and the gate pass on a runner of it. Then add its row to CI's `app` job, and its archive and its gem to the list in the **Collect the apps** job.

### Where CI differs from Cutter's examples

- **The macOS app is built [on Linux](building-the-app.md#the-macos-app-is-built-on-linux).** A release would otherwise wait for a macOS runner, and GitHub often has none free.
- **Collect the apps fails when an app or a gem is missing.** Cutter's example only merges the files. People on a system whose gem is missing would get the gem without an app, and nobody can add a file to a release that is out. When the job fails, run the job that builds the missing file again.
- **The Release job goes without the App's environment on a `bisect/` branch.** The environment is open to trunk, `release/` branches, and version tags alone, so GitHub would refuse to start the job on a branch of the build cop's.
- **The names of the GitHub App's variable, secret, and environment** are `RELEASE_APP_ID`, `RELEASE_APP_PRIVATE_KEY`, and `release`, as in setdef's other projects.

### The version in the guides

Some lines of the how-to guides give RDoculous's version, and `.config/cutter.yml` lists each with the text around it, so that Cutter writes every new version there. When you reword such a line, or add one, change that file too. `rake cutter:lint` fails when a listed line is gone, and `test/gate/guide_versions_test.rb` when a line isn't listed.

### Upgrading Cutter

Read [Cutter's changelog](https://github.com/setdef/Cutter/blob/trunk/CHANGELOG.md), then move its version everywhere in one commit:

- the pins in `ci.yml` and `build-cop.yml`;
- the `cutter` that the gate runs, in `mise.toml`, with the SHA-256 of each archive;
- the address in the first line of `.config/cutter.yml`.

The gate fails until they agree.

### Yanking a release

Cutter's guide [Fix a release that broke compatibility](https://github.com/setdef/Cutter/blob/trunk/docs/how-to/fix-a-breaking-release.md) leaves the broken version on GitHub. A yank here takes it off, because mise and every workflow that calls `github-pages.yml` at its tag would otherwise go on installing it.

The maintainer decides whether to yank a release. Nobody yanks one, or marks its section `[YANKED]`, without that decision, and an issue that someone else wrote or accepted isn't enough.

A yank is for a release that nobody should install anymore, such as one that can publish a private file. Once the maintainer has decided:

1. Release the version that replaces it, with a `CHANGELOG.md` entry that says what is wrong with the old one. Trunk's how-to guides give the newest release's version, so if you delete the newest release first, they give a version that nobody can install.
2. Delete the release on GitHub and keep its tag, as `gh release delete vX.Y.Z` does without `--cleanup-tag`. Cutter counts the tag when it picks the next version. Without the tag of the newest release, it could pick that version again, and [GitHub never lets the name of an immutable release's tag be used again](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases).
3. If RubyGems.org has the version, yank its gems there, as an owner of the gem: `gem yank rdoculous --version X.Y.Z --platform PLATFORM`, once for each platform that `gem list --remote --exact --all rdoculous` lists for it. Start with the platform `ruby`. As long as that gem is there, someone whose system's gem is gone gets it instead, and reads that RDoculous has no build for their system.
4. Add ` [YANKED]` to the end of the release's heading in `CHANGELOG.md`, as [Keep a Changelog](https://keepachangelog.com/en/1.1.0/#yanked) has it, and change nothing else in the section, since [CONTRIBUTING.md](../../CONTRIBUTING.md#writing-things-down) keeps dated sections as they are. Keep the heading's link, since the tag's page stays.

People who have pinned the version find out when something next downloads it:

- A workflow that calls `github-pages.yml` at the release's tag or commit fails where it installs RDoculous. Nothing is deployed, so the project's site stays as it was.
- mise, `curl`, and anything else that downloads an archive of the release gets a 404.
- `gem install` of the version fails, and so does `bundle install` in a project whose `Gemfile.lock` has it, on a computer that doesn't have the gem yet.
- Copies that are already installed keep running, and nothing warns their users.

When the yanked version is the newest of a `release/` branch, put the fix in your first push to that branch. Cutter counts the entries of a tag without a release on GitHub as unreleased, so a push without the fix would release the next patch without it.

RDoculous's [docs site](#rdoculouss-docs-site) still builds docs from the tag. While the yanked release is the highest of its minor version, the how-to guides in that version's docs tell readers to install it.

## The weekly run on macOS

CI doesn't run on macOS, since GitHub often has no macOS runner for a job, and a release would wait for one. `macos.yml` runs the gate on macOS, builds the app there, and runs it from its archive, once a week and when a maintainer starts it, so that a change that breaks RDoculous on macOS doesn't go unnoticed. Nothing waits for it: no push, no release, and not the build cop, which reads only the runs of CI and Gate. It also uploads the app's gems, compiled for macOS, which CI [builds the macOS app from](building-the-app.md#the-macos-app-is-built-on-linux). Start it by hand [before you move Fledge or a gem with an extension](building-the-app.md#before-you-move-fledge-or-a-gem-with-an-extension).

A failed run doesn't file an issue. GitHub notifies the account that created the workflow, or that changed its cron line since, and, for a run started by hand, whoever started it. Anyone else finds the failure among the workflow's runs in the repository's Actions tab.

## The weekly run of Poka-Yoke Mutation

Poka-Yoke Mutation runs the tests once for each defect it puts into the code. Over all of `lib/`, that takes between 160 and 210 minutes of a runner's time (checked 2026-12-27 over eight runs), and setdef's repositories share GitHub's runners. So `mutation.yml` runs it once a week, on a schedule and in no other way: a person can't start it, running an ended run's jobs again verifies nothing, and no push or release waits for it.

What it finds goes into one issue, "What the weekly mutation testing found". Each run that finds a defect no test rejects comments there, or opens the issue, and the next run that finds none closes it. A run that couldn't finish comments there too, and GitHub shows it as failed. A run that finished passes whatever it found, because GitHub shows its result on trunk's newest commit, which isn't at fault for the defects.

To answer a defect, add or change a test that rejects it, or change the code so that the defect can't be there. Check the answer without Poka-Yoke Mutation: make the change that the issue shows, run the tests, see one fail, and undo the change.

### Shards

`mutation.yml` splits the scope into four shards, one job each, because GitHub ends a job after six hours. A usual run of the longest shard takes up to 90 minutes, and about one runner in ten takes nearly twice as long as usual for the same shard (checked 2026-12-25 over ten runs), so one job for the whole scope could reach that limit. More processes in one job wouldn't help, since pym already starts one for each processor. The jobs run one after another, so that the run never holds more than one runner. A file's shard comes from its path, so the shards aren't equally long.

A later release of pym isn't pinned, since from 0.2.3 on it can count a slow test run as a detected defect ([#218](https://github.com/setdef/RDoculous/issues/218)). Once `mise.toml` has a release that verifies the whole scope on one runner within two hours, go back to one job that runs `rake pym`, and delete this section, `tasks/pym/`, and `test/gate/pym_shard_test.rb`.

## The workflow that projects call

`github-pages.yml` is a reusable workflow for projects that build their docs with RDoculous. `docs-site.yml` calls it too, for [RDoculous's docs site](#rdoculouss-docs-site).

- **The caller's pin chooses the release.** The workflow installs the release whose tag points at the commit the caller pinned, since that commit is what tag, branch, and SHA pins share. A version file at that commit would contain the last release's version on any commit between releases, and building from source would run code no release shipped.
- **The app comes from the release's assets,** so the workflow needs nothing installed from the caller's project.
- **The build starts from the caller's default branch,** whatever event started the run, because RDoculous labels the checkout `trunk`.

A fix to this workflow reaches a project only when its maintainers move their pin.

## RDoculous's docs site

Every release publishes RDoculous's site, at <https://setdef.github.io/RDoculous/>, a patch of an older version too. The newest RDoculous builds it each time. CI's last job starts `docs-site.yml` at the newest release's tag, and that workflow calls `github-pages.yml` by its path. The caller's commit is then the tag's, which is how `github-pages.yml` finds the release.

The site isn't a job of CI, for two reasons:

- **A failed deploy would hold releases back.** It would turn trunk red, and Cutter doesn't make a version while trunk is red.
- **CI runs for the commit that someone pushed,** and the tag is on the one that Cutter made in the run. `github-pages.yml` would need an input for the release, which every project that calls it could set too.

The build cop doesn't follow `docs-site.yml`. When it fails, its **Docs site issue** job opens an issue, which stays open until a later attempt or release publishes the site.

Two mistakes fail the **Docs site** job:

- **`.config/rdoculous/config.kdl` has a setting that the release doesn't know.** The settings come from trunk's tip, which can be newer than the released commit, and the app from the release. Use a setting there only after a release has it.
- **A link in an older version's docs leads nowhere.** Each deploy builds every version's docs with the newest release, whose link check can find what an earlier one didn't. A release can't change, so leave the file out with `exclude` in `.config/rdoculous/config.kdl`.

To publish the site again, put the cause right, then start the workflow at the newest release's tag: `gh workflow run docs-site.yml --ref vX.Y.Z`. At an older tag, it would replace the site with that older release's build.

## Traps

- **Keep trunk as the default branch.** From 1.0.0 on, Cutter lets `stable` take its place, but `github-pages.yml` builds the site's trunk docs from the default branch.
- **Don't let a job that runs RDoculous's code, or a gem's, write to the repository.** Only Cutter's workflows have `contents: write`.
- **Moving or renaming `github-pages.yml` breaks every caller,** since GitHub doesn't follow a reusable workflow that moved. So does dropping the `x86_64-linux` row from CI's `app` job, or renaming its archive or the folder inside it, which the workflow installs.
- **Keep the hidden line that starts the body of the Docs site issue, and of the mutation testing one,** when you edit the issue. The workflow finds its issue by that line, and opens another without it.
- **mise's version is in several places:** the `version` of each mise-action step, in `gate.yml`, `ci.yml`, `macos.yml`, and `mutation.yml`, and in `ci.yml`'s `app` job, the URL that the "Start manylinux" step downloads mise from and each Linux row's `mise` archive and its `mise-sha256`. Move them together.
- **`Gemfile.lock` lists every platform that CI and `macos.yml` build on,** since both install with `BUNDLE_FROZEN`.
- **`macos.yml` repeats steps of CI's `app` job.** Make a change to one of those steps in both.
- **`pym` by name runs the newest release its Ruby has,** and the Ruby that `mise.toml` pins also has the releases that other projects with the same pin install. So `rake pym` asks RubyGems for the release `mise.toml` pins.
- **When you move Poka-Yoke Mutation to a later release,** read its changelog for options that `.config/pym/config.kdl` uses, and for changes to its clear-text log, which `mutation.yml` reads.
