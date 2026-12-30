<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How RDoculous is tested and released

This page is for people who change RDoculous's GitHub Actions workflows or its release. Each tool's documentation says what it does: [Cutter](https://github.com/setdef/Cutter)'s pages at the tag each workflow pins, Poka-Yoke Mutation's, Fledge's, and GitHub's. This page says how RDoculous fits them together, and why.

## Three workflows

- **Gate** (`gate.yml`) runs the gate on Linux, once for each push to trunk.
- **CI** (`ci.yml`) runs the gate on Linux and Windows, and builds the app for each platform and runs all but the macOS one. Then it releases, and starts the workflow that publishes [RDoculous's docs site](#rdoculouss-docs-site). Pushes that arrive during a run are tested together in the next one.
- **Build cop** (`build-cop.yml`) finds and reverts the commit that broke trunk, or a `release/` branch, after either of the others fails.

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

Nobody tags or publishes by hand. CI, on trunk or on [a `release/` branch](#a-patch-of-an-older-version), makes a release when `CHANGELOG.md` lists something under `## [Unreleased]`, so an entry there is a request to release. A change that people can notice has its entry in its commit, so never leave an entry out, or take one out, to keep a release from coming. Land a change that shouldn't go out yet with its feature toggle off, where nobody can notice it, and add its entry in the commit that turns the toggle on.

`.config/cutter.yml` lists `version.rb`, `Gemfile.lock`, and the lines of the how-to guides that give the version, with the text around it on each. Cutter writes the version there in the commit that it tags, so the docs built from a release's tag give that release. While CI runs, trunk's guides give a version that nobody can install yet.

Cutter releases nothing while it can't find one of those lines. When you reword one, or give the version on another line of those guides, change the file too. `test/gate/guide_versions_test.rb` fails until the two agree.

RDoculous releases only `0.X.Y` versions. Cutter never picks 1.0.0, and releases it when someone pushes the tag `v1.0.0`. So that is the one tag that CI runs for, and CI's **Version is 0.X.Y** job fails the run. Cutter doesn't file an issue for it. It releases nothing else from trunk until someone deletes the tag, and reverts the tag's commit if that dates 1.0.0 in the changelog.

A release ships an app for Linux and for Windows, each on x86_64 and ARM64, and for macOS on ARM64, and [each app as a gem too](building-the-app.md#the-gems). CI runs the gate on Linux and Windows before it builds their apps, so the code of each of those apps passed its tests on the system it ships for. Each is a row of CI's `app` job. To ship another platform, make `bin/setup` and the gate pass on a runner of it, then add its row, and its archive and its gem to the list in CI's **Collect the apps** job. The macOS app is the exception: CI [builds it on Linux](building-the-app.md#the-macos-app-is-built-on-linux), and only [the weekly run](#the-weekly-run-on-macos) tests RDoculous on a Mac.

### The run of a release

The run of CI for the push that asks for a release makes it:

1. **Prepare**, Cutter's job, commits the version and the dated heading of the changelog to the branch, on top of its newest commit. The commit is titled `chore: release vX.Y.Z`.
2. The jobs after it check out that commit, test it, and build the apps from it.
3. **Release**, Cutter's job too, tags the commit once every other job has passed, and publishes the apps that the run built.

A release thus ships what its run tested, and takes one run of CI. In a run with nothing to release, Prepare gives the other jobs the run's commit, and they do the same work, so that a commit that breaks an app turns trunk red before anyone asks for a release.

A release has the archive and the gem of every app that CI builds, or it doesn't come out. Cutter publishes the files that the run gives it, and can't know which a release should have, so **Collect the apps** fails when one is missing, and says which. Each app's artifact stays in the run after that job has read it. So when you run one app job again, or the run's failed jobs, the other apps come from the attempt before, and the release is whole. When the job reports a missing file, run the job that builds it again. The build cop can't do that for a job that passed, so it may take Cutter's commit back first, and then your next push releases the changes.

When the run fails, the build cop runs the failed jobs again. If they fail again, it reverts Cutter's commit, which puts the entries back under `## [Unreleased]`, and then looks for the commit that broke trunk.

Two things make a release wait for another run:

- **A release that is on its way.** Cutter releases one version at a time. What you push meanwhile comes out in the next run.
- **A red branch.** Cutter doesn't make a version while the branch's newest finished run of CI failed. The next run that passes releases nothing, and Cutter then starts the one that does.

Gate doesn't run for Cutter's commit, whose code CI is testing. When the first push after a release breaks trunk, Gate has no run of the commit before it, and the build cop waits for CI's run of the push.

### The gems on RubyGems.org

Once a release is on GitHub, CI's **RubyGems.org** job has Cutter push its gems, but only while the repository's variable `RUBYGEMS` is `true`. Until RubyGems.org trusts the job, Cutter would file an issue for each release. When it can't push a gem, it files an issue too, and the release stays on GitHub.

Nobody can replace a version on RubyGems.org, so install the gems of a release from its page on GitHub, each on its system, before the first version goes there. Then the maintainer:

1. runs `cutter connect rubygems --dry-run`, which shows what the next command would push: the gems of the newest release;
2. runs `cutter connect rubygems`, which pushes them, and has RubyGems.org trust the job;
3. runs `gh variable set RUBYGEMS --body true`.

### Runs that Cutter starts

GitHub doesn't start a workflow for a push made with a run's token, so Cutter starts CI and Gate itself: after a revert, on a release branch that it brings a fix to, and on trunk when a change waited for a release.

In the last case, CI's run of the push that brought the change is often waiting too. So a run that Cutter starts is in the concurrency group of the pushes, where it replaces the waiting run. In a separate group, which Cutter's reference asks for so that no push replaces the run, both would test the same commit. Here a push may replace Cutter's run, because the push's run tests everything that Cutter's would have, and releases it.

When GitHub fails a request, Prepare passes without making a version, and the next run makes it. To release before the next push, start CI: `gh workflow run ci.yml --ref trunk`. The Release job fails instead, and the build cop runs it again for a day. When a later run can't put it right, Cutter files an issue that says what to do.

### A patch of an older version

To fix a version that trunk has moved past, such as 0.11 once trunk has released 0.12.0, fix the bug on trunk first. Cutter releases patches of that version from a branch named `release/0.11`, and Cutter's `docs/how-to/patch-release.md` has the steps.

Cutter brings each security fix that it releases from trunk to the newest minor version below trunk's by itself: it cherry-picks the fix onto that version's branch, cuts the branch from the version's newest tag when it isn't there, and releases the next patch, such as `v0.11.2`, once the branch's CI passes. Below 1.0.0, that takes `before-1.0: true` under `backports` in `.config/cutter.yml`. A security fix here is a commit that adds entries under `### Security`, and none under `### Added`, `### Changed`, `### Deprecated`, or `### Removed`, or marked `**Breaking:**`, so keep a security fix in such a commit.

Any other fix is yours to bring over, since `fixed` is an empty list under `backports`. So is a security fix that Cutter skips because its cherry-pick conflicts, or that the build cop reverts because the branch's CI fails with it. Cherry-pick it onto the branch with `git cherry-pick -x`. Cutter releases it in [the branch's run of CI](#the-run-of-a-release), and then copies the patch's section to trunk's changelog. While the branch is red, Cutter doesn't bring fixes to it, and files an issue.

- **Cut a branch only once trunk has released a later minor version.** Before that, an addition or a fix on trunk calls for the same patch as one on the branch. Once the branch releases that patch, trunk can't release until its changelog calls for the next minor version.
- **A release branch releases patches alone.** It releases nothing while its changelog has a new entry that calls for the next minor version, one marked `**Breaking:**` or listed under `### Removed`.
- **A branch starts with the workflows and the `.config/cutter.yml` of the tag it is cut from,** whoever cuts it, and its runs use the Cutter that is pinned there. This page describes Cutter 3. When the tag's pins are older, cherry-pick the commits that moved trunk's onto the branch, with `git cherry-pick -x`. Cutter's jobs, its pins, its settings, and the tests of them in `test/gate/` have to move together. Keep the branch's lines under `version-files`, which describe the branch's guides, and its pins of mise and of the images in the `app` job, which go with its `mise.toml`.
- **After a yank, put the fix in your first push to the branch.** When the newest tag has no release on GitHub, Cutter counts its entries as unreleased, so a push of the pins alone would release the next patch without the fix.
- **The docs site and GitHub's latest release don't move.** Only a release from trunk publishes the site, so the patch's docs reach it with trunk's next release. The latest release stays the highest version.

### Stopping a release

Until Cutter tags its commit, a push to the branch, trunk or a `release/` one, can stop the release, even while the run of CI goes on. Cutter looks at the branch right before it makes the tag.

- **To take one change out, revert Cutter's commit first and then the change's,** as in `git revert --no-edit RELEASE CHANGE`. Cutter's commit moved the change's entry, so git may stop at a conflict in the other order. The run of your push then releases the other changes. You may reword the messages, but keep git's line `This reverts commit <SHA>.`, since Cutter tells a revert by it. A fix on top of the change doesn't stop its release.
- **To hold everything back, revert Cutter's commit, and then every commit that brought a change listed under `## [Unreleased]`, entry and all,** newest first, as in `git revert --no-edit RELEASE NEWER OLDER`. Do that when you don't know which change is at fault. `git log --oneline vX.Y.Z..RELEASE~ -- CHANGELOG.md`, from the last release's tag, lists the commits that edited the changelog since. With nothing left under the heading, Cutter releases nothing. To release a change after all, revert its revert, which brings back its entry too. If you revert Cutter's commit alone, the next push releases the changes again.

Canceling the run stops the release too, and the build cop then reverts Cutter's commit. The next push releases the changes, so revert one that isn't fit to go out.

### Yanking a release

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

RDoculous's site, at <https://setdef.github.io/RDoculous/>, is built after each release from trunk, by the release just published, as every project's is. CI's last job starts `docs-site.yml` at the release's tag, and that workflow calls `github-pages.yml` by its path. The caller's commit is then the tag's, which is how `github-pages.yml` finds the release.

The site isn't a job of CI, for two reasons:

- **A failed deploy would hold releases back.** It would turn trunk red, and Cutter doesn't make a version while trunk is red. No revert unpublishes a release, so the build cop couldn't put it right.
- **CI runs for the commit that someone pushed,** and the tag is on the one that Cutter made in the run. `github-pages.yml` would need an input for the release, which every project that calls it could set too.

The build cop doesn't follow `docs-site.yml`. When it fails, its **Docs site issue** job opens an issue, which stays open until a later attempt or release publishes the site.

Two mistakes fail the **Docs site** job:

- **`.config/rdoculous/config.kdl` has a setting that the release doesn't know.** The settings come from trunk's tip, which can be newer than the released commit, and the app from the release. Use a setting there only after a release has it.
- **A link in an older version's docs leads nowhere.** Each deploy builds every version's docs with the release just published, whose link check can find what an earlier one didn't. A release can't change, so leave the file out with `exclude` in `.config/rdoculous/config.kdl`.

To publish the site again, put the cause right, then start the workflow at the newest release's tag: `gh workflow run docs-site.yml --ref vX.Y.Z`. At an older tag, it would replace the site with that older release's build.

## Traps

- **Don't rename a job of CI or Gate, or change a matrix row's platform, while trunk is red.** The build cop judges a red batch by the names of the jobs that failed. At any time, it takes a renamed job, or a row added to a matrix, for a job that wasn't there before, and reverts the commit that brought it when the job fails.
- **In a run that may release, skip steps and not jobs.** Cutter counts a skipped job as one that didn't pass, and releases nothing. CI skips whole jobs only for the tag `v1.0.0`.
- **Give each checkout in a job of CI `ref: ${{ needs.prepare.outputs.commit }}`,** and list the job in the `needs` of Release. Without the `ref`, the job tests or builds the commit before Cutter's, whose files state the version before, and nothing fails. `test/gate/ci_workflow_test.rb` finds both mistakes.
- **Don't let a job that runs RDoculous's code, or a gem's, write to the repository.** Only Cutter's workflows, each pinned to a commit, have `contents: write`.
- **Moving or renaming `github-pages.yml` breaks every caller,** since GitHub doesn't follow a reusable workflow that moved. So does dropping the `x86_64-linux` row from CI's `app` job, or renaming its archive or the folder inside it, which the workflow installs.
- **CI passes the `release` environment to Cutter only on trunk, `release/` branches, and version tags.** The environment's secrets include the key of the GitHub App that lets Cutter push changes to `.github/workflows/`, and GitHub won't start a job in that environment on the build cop's `bisect/` branches.
- **A rebase over Cutter's commit can put your changelog entry under the released version's heading,** without a conflict, because git finds the lines beside it there. After such a rebase, move the entry back under `## [Unreleased]` before you push. If you push it where it is, the next release lists it when your commit changes more than documentation, and otherwise Cutter files an issue.
- **Never write a higher version into `version.rb` by hand.** Cutter would stop releasing until the changelog calls for a higher one.
- **Keep the hidden line that starts the body of the Docs site issue, and of the mutation testing one,** when you edit the issue. The workflow finds its issue by that line, and opens another without it.
- **mise's version is in several places:** the `version` of each mise-action step, in `gate.yml`, `ci.yml`, `macos.yml`, and `mutation.yml`, and in `ci.yml`'s `app` job, the URL that the "Start manylinux" step downloads mise from and each Linux row's `mise` archive and its `mise-sha256`. Move them together.
- **`Gemfile.lock` lists every platform that CI and `macos.yml` build on,** since both install with `BUNDLE_FROZEN`.
- **`macos.yml` repeats steps of CI's `app` job.** Make a change to one of those steps in both.
- **`pym` by name runs the newest release its Ruby has,** and the Ruby that `mise.toml` pins also has the releases that other projects with the same pin install. So `rake pym` asks RubyGems for the release `mise.toml` pins.
- **When you move Poka-Yoke Mutation to a later release,** read its changelog for options that `.config/pym/config.kdl` uses, and for changes to its clear-text log, which `mutation.yml` reads.
