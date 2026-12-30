<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How RDoculous builds its app

This page is for people who change how RDoculous becomes a [Fledge](https://github.com/setdef/Fledge) app. Fledge's, mise's, and Rust's documentation say what those tools do; this page says how RDoculous uses them, and why. The steps that build the app are in `.github/workflows/ci.yml`, after `bin/setup`: in the `app` job for Linux and Windows, and in the `mac-app` job for macOS.

## What goes into the app

The app contains the whole tracked checkout, tests and documents included. Those files are public already, so shipping them costs only their size: in v0.4.0's `x86_64-linux` archive of 65.6 MB, `test/`, `tasks/`, and `docs/` take about 83 KB compressed (checked 2026-12-12).

## The gate runs on the Ruby that ships

`mise.toml` installs the build of Ruby that Fledge's runtime contains: Outfit's `default` ruby, from the release that the `outfit` pin lists in `runtime/sources.yml` of setdef/Fledge, at the tag of the Fledge that `mise.toml` installs. Every system has one Fledge and one Ruby. A change that breaks RDoculous on that Ruby then fails the gate before the push, instead of CI's run of the built app after it. mise's `ruby` tool can't stand in for it: it installs another build, and on Windows only RubyInstaller's.

The gate doesn't cover the way an app starts that Ruby. Fledge replaces `bin/ruby`, RubyGems looks for gems only in the runtime's gem folder, and the app's launcher sets aside the person's `RUBY*`, `GEM_*`, and `BUNDLE_*` variables. Only the "Run the app from its archive" step, in CI and in `macos.yml`, runs an app that way.

That step has each app build RDoculous's site, and then a repository with several gems, which `test/support/several_gems.rb` makes. For several gems, RDoculous [starts itself again for each one](building-a-site.md#processes), and an app that can't do that still builds one project.

## Notices of the crates in the app's gems

Fledge writes the notices of Ruby and of what it compiles into the runtime, and leaves the app's gems out of them (Fledge's licensing reference, "Your app's own gems"). Most gems ship their licenses in their folders. commonmarker, selma, ferro-kdl, and ferro-usage_lib also compile Rust crates from crates.io into their extensions, and ship none of those crates' licenses, so RDoculous ships them in `LICENSE-crates.txt`.

- **A person runs `rake notices`, and a test of the gate says when.** Writing the file needs cargo and every crate's source, which a runner whose gems came from a cache doesn't have. So `LICENSE-crates.txt` gives the SHA-256 of each gem's `Cargo.lock`, and the gate compares only those with the installed gems'.
- **The task reads the dependencies of every platform a release ships,** since a crate can be a dependency on one platform alone. commonmarker compiles windows-sys, for one, only on Windows.
- **A proc-macro crate counts, with the crates it depends on.** It runs in the compiler and isn't linked, but the Rust Reference says its output replaces the macro's invocation, so code it writes ends up in the extension. An unneeded notice costs a few lines; a missing one could leave a license's condition unmet.
- **`build/notices/` has what a crate leaves out:** the license of a crate that ships none, and the licenses of work that a crate compiles in without its notice, such as Unicode's data files or syntect's syntaxes. Nothing in a crate's metadata shows the second kind, so a folder there is for one version of a crate, and the task stops once a gem compiles in another version, until someone reads what that version compiles in.
- **The app contains the source of the crates under MPL-2.0.** Section 3.2(a) of that license requires that the source of what is distributed compiled "must also be made available in Source Code Form". A URL alone would leave that to crates.io, so `rake sources` downloads the crates into `build/sources/` before a build of the app. Git ignores that folder, since `CONTRIBUTING.md` bars copying a copyleft file into the repository without the maintainer's permission, and `fledge.kdl` lists it so that Fledge ships it anyway.

## Notices that a gem lacks

A gem can contain other people's work without the notice that the work's license asks for. RDoc 8.1.0 has the Silk Icons in its Darkfish theme and credits Mark James, but doesn't say that they're under CC BY 2.5. Section 4(a) of that license asks for its text or its address with every copy. The app has such notices in `LICENSE-gems.txt`, so that every gem in it stays as its authors released it.

A person writes that file, since nothing in a gem shows what it leaves out. When a gem in it moves to another version, a test of the gate fails until someone has read what that version contains.

## RDoculous's changes to commonmarker and selma

The Windows Ruby's Strings and Arrays have lengths of 64 bits (`rb_len_t`), and magnus, the crate through which commonmarker and selma reach Ruby, passes 32 bits, through 0.9.4. Neither gem compiles there as released. RDoculous compiles both with a magnus 0.9.4 that passes 64, and does so on every system, so that each system has the same gems.

`bin/setup` makes commonmarker 3.0.1.1 and selma 0.5.4.1 in `vendor/cache/`, which Git ignores, where Bundler and Fledge look for the gems that `Gemfile.lock` lists. Each is its release, with magnus in `vendor/magnus/` and the patches of `build/patches/` applied:

- `magnus-0.9.4.patch` is setdef/Ferro's change to magnus, with which ferro-kdl and ferro-usage_lib are compiled.
- A gem's patch, such as `selma-0.5.4.1.patch`, has Cargo compile that magnus. Its name gives the gem's version: the release's, and a number that counts RDoculous's changes to it.

mise downloads the two releases and magnus as `mise.toml` pins them, each with its SHA-256. Nobody publishes or hosts a changed gem. To make the gems without the rest of `bin/setup`, such as in a new worktree where Bundler can't find them, run:

```sh
mise x -- ruby tasks/patched_gems/patched_gems.rb
```

It leaves alone a gem that is there already with the SHA-256 that `Gemfile.lock` has.

A gem file comes out with the same bytes on every system, so that `Gemfile.lock` can have one SHA-256 for it. The script gives its files the release's date and one mode, and writes "unknown" as the system in each gzip header.

Other ways to get the change into the two gems lost (setdef/RDoculous#233):

- **Cargo's settings.** `[patch.crates-io]` there leaves selma as it is, since selma locks an older magnus. `paths` reaches it with a warning that this will become an error, and would go on replacing a later magnus that has the fix.
- **Forks in Git repositories.** Fledge ships the whole checkout of a gem that comes from Git, and the tests of both gems have other projects' work in them, some of it under CC BY-SA 4.0.
- **Folders in this project.** Bundler doesn't compile the extension of such a gem, so each clone would have to compile both before `bundle exec` finds them.
- **Git repositories that each computer makes.** Fledge keeps a mirror of the first clone's, so the build of a second clone on one computer fails once a patch has changed.

### Lengths on Windows

A gem whose magnus reads 32 bits of a length can still compile and load, on a Ruby that has the width of `rb_len_t` in `CPPFLAGS` alone, and then reads every String of less than 2 GiB right. So `test/support/long_strings.rb` passes a String of 2 GiB to each gem of the app that is written in Rust. The gate runs it on the gems that Bundler compiled, and CI's `app` job runs it in each app, on the gems that Fledge compiled.

The gate also fails when a gem written in Rust takes magnus from crates.io, so that a later release of commonmarker or selma can't come in without the change unnoticed.

### Change a patch

A patch is in the format of `git apply`, which applies it to the folder of the release, magnus's to `vendor/magnus/` in it. The gem gets the release's files and those of `vendor/`, so a file that a patch adds anywhere else is left out.

1. Change the patch.
2. Give it the next number, as in `git mv build/patches/selma-0.5.4.1.patch build/patches/selma-0.5.4.2.patch`. After a change to magnus's patch, give both gems' patches their next numbers.
3. Set the same version in `Gemfile`.
4. Run `mise x -- ruby tasks/patched_gems/patched_gems.rb`, then `mise x -- bundle install --no-cache`, which writes the version and its SHA-256 into `Gemfile.lock`.
5. Run `mise x -- bundle exec rake notices`, then the gate, on Windows too.

Without a new number, the script stops, since `Gemfile.lock` has the SHA-256 of the gem from before.

### Move a gem to a later release

1. In `mise.toml`, set the version, the URL, and the SHA-256 that RubyGems.org gives for the release.
2. Rename the gem's patch for the release, such as `selma-0.5.5.1.patch`, and set that version in `Gemfile`.
3. Make the patch apply to the release's `Cargo.toml` and `Cargo.lock`. If the release locks a magnus later than 0.9.4 that still passes 32 bits, move magnus's pin and patch too.
4. Follow steps 4 and 5 of [Change a patch](#change-a-patch).
5. Run `macos.yml` [before you push](#before-you-move-fledge-or-a-gem-with-an-extension).

### Go back to a gem's release

Once a later release of the gem locks a magnus that passes 64 bits:

1. Delete the gem's patch, its pin and its `RDOCULOUS_` variable in `mise.toml`, and its name in `PatchedGems.make` and in `test/gate/patched_gems_test.rb`.
2. In `Gemfile`, replace the gem's version with `force_ruby_platform: true`. Leave out `force_ruby_platform` if the release has precompiled gems that allow the Ruby that `mise.toml` pins.
3. In `test/gate/patched_gems_test.rb`, let the gem take the magnus release that has the fix from crates.io.
4. Run `mise x -- bundle update selma`, with the gem's name, since `bundle install` would keep the version in `Gemfile.lock`. Then run `mise x -- bundle exec rake notices` and the gate, on Windows too, and run `macos.yml` [before you push](#before-you-move-fledge-or-a-gem-with-an-extension).

When neither gem needs the change, delete `tasks/patched_gems/`, `build/patches/`, the magnus pin, the test, and the step and `--no-cache` in `bin/setup`.

### Follow a move of Ruby that changes the bytes

A later Ruby can write other bytes into the same gem, through its RubyGems or its zlib. The script then stops, though no patch changed.

1. In `Gemfile.lock`, under `CHECKSUMS`, delete `sha256=...` from the lines of commonmarker and selma.
2. Run `mise x -- ruby tasks/patched_gems/patched_gems.rb`, then `mise x -- bundle lock --add-checksums`, which writes the SHA-256s of the new files into `Gemfile.lock`.

## The Linux apps are built on their runtime's glibc

A gem compiled from source needs the glibc of the computer it was compiled on, or a newer one. Fledge's `x86_64-linux` runtime runs on glibc 2.28 and later, but an app built on `ubuntu-24.04` needs that runner's 2.39 (Fledge 0.21.0's warnings for ferro-usage_lib 0.12.0, checked 2026-12-13), and many computers and CI containers have an older one, such as Debian 12's 2.36. So CI builds each Linux app in the PyPA `manylinux` image that Fledge builds that platform's runtime in, and runs the built app there, where an app that needs a newer glibc fails.

The gate still runs on the runner, because nothing compiled for the tests ships. The container has a separate home folder for the same reason: the runner's has gems compiled against the runner's glibc.

The `aarch64-linux` app needs glibc 2.39, as Fledge's default runtime for that platform does (Fledge v0.28.0's release notes). Two ways around that lost (setdef/RDoculous#148):

- **Fledge's opt-in runtime for ARM64 Linux** runs on glibc 2.28. Every platform's app would then build on an opt-in runtime, which contains components under the LGPL, CPL-1.0, MPL-2.0, and CC-BY-2.5, and the ARM64 app would also carry glibc's start code and about 19 MB of its source (Fledge's `fledge.kdl` reference, "accept-additional-license-obligations").
- **Dropping `aarch64-linux`** would leave every ARM64 Linux user without an app.

## The macOS app is built on Linux

GitHub often has no macOS runner for a job, so a release that needed one would wait for it. Fledge builds the macOS app on Linux, all but the extensions of commonmarker, selma, ferro-kdl, and ferro-usage_lib, which only a Mac can compile. `macos.yml` compiles them with `fledge vendor` and uploads them as a workflow artifact, and CI's `mac-app` job downloads them. The job takes an artifact of this repository's own commits only, because a pull request from a fork can run a workflow that uploads one under any name, and the gems in it would ship in a release.

- **The artifact's name says what the gems were compiled from.** `rake mac_gems` makes it from what Fledge compiles a gem again for: the versions of the gems with an extension, those of the gems they depend on, and the version of Fledge, since each one brings its Ruby. So a commit that moves one of them doesn't get the gems of another commit, and the commits before it still get theirs.
- **The gems are an artifact, not a cache entry or files of the repository.** GitHub evicts cache entries once a repository has more than 10 GB of them, and a commit that moved nothing would then fail. Committed, the gems would add several megabytes to the repository's history with each move, and selma's contains crates under MPL-2.0, a copyleft license.
- **GitHub keeps an artifact of a public repository for 90 days at most,** and each weekly run of `macos.yml` uploads another. So a commit that moved nothing finds its gems unless `macos.yml` has failed for 90 days.
- **CI doesn't run the macOS app,** which takes a Mac. `macos.yml` runs an app that Fledge built from the same files. The app that CI builds has other signatures, since Fledge signs a macOS app ad hoc on Linux.

### Before you move Fledge or a gem with an extension

When a commit moves one of these, and `macos.yml` hasn't compiled the gems for it, CI's `mac-app` job fails, and the build cop reverts the commit. So run `macos.yml` before you push it to trunk:

1. Run `bundle exec rake mac_gems` on trunk and on your commit. If it prints the same name for both, you're done.
2. Push your commit to a throwaway branch, and start `macos.yml` on it: `gh workflow run macos.yml --ref BRANCH`.
3. When the run has passed, push the commit to trunk, and delete the branch. When GitHub can't find a macOS runner for a run, it ends the run as failed, which took it 33 minutes on 2026-12-27, and the run's page says that the job "was not acquired by Runner". Run it again until a runner takes it.

## The gems

With `packages` in `fledge.kdl`, Fledge writes each app as a gem too, so that people can install RDoculous with `gem install` and from a `Gemfile`. The Ruby that they have runs only RubyGems and the gem's command, which starts the app. A release has one gem for each system, and one that has no app in it, which stops the installation on any other system and says why.

- **An ordinary gem would undo what the app is for.** RDoculous would run on the project's Ruby, and RDoc, at the one version that RDoculous takes, would be in the project's bundle. The ordinary gem, which `gem build rdoculous.gemspec` writes, has the same file name as the gem that has no app in it. So CI's **Collect the apps** job tells the two apart by what they depend on, and refuses a gem that depends on anything.
- **CI installs each gem but the macOS one, and builds a site with it,** on the system that it's for, before a release has it. `macos.yml` does so on a Mac, with a gem that Fledge built from the same files. The Ruby in both is the one that `mise.toml` pins, and not the runner's, since not every runner has one.
- **`fledge.kdl` has the license again,** as `AGPL-3.0-or-later` alone. Fledge reads the gemspec's list as a choice, and the gem's page would then offer all of RDoculous under MIT-0. The page gives RDoculous's license, as the README does. A list of the licenses of all that the gem contains would hide it, and RubyGems refuses a license longer than 64 characters. So the description says that the gem has other projects' work in it, with their licenses.

## The Windows app is built with mise's MSYS2

The Windows Ruby is a MinGW build, and a stock Windows computer has neither the compiler it was built with nor the `make` and shell that a gem's Makefile runs under. mise installs an archive of MSYS2 that has all three. Rust targets MinGW too, since its default MSVC toolchain links with Visual Studio's linker.

The build uses that one MSYS2 throughout, because a program of one MSYS2 can crash when a program of another starts it. Fledge takes the first MSYS2 it finds, and GitHub's runners have one with no compiler in `C:\msys64`, so mise sets `MSYS2_PATH`, where Fledge looks first, to the one it installed.

### The libclang

bindgen, which the Rust gems build with, adds the include folders of the first `clang` it finds to its parse of Ruby's headers, and a libclang of another version fails on them. x64 compiles with GCC, so nothing there needs a `clang`, and the libclang is PyPI's, as on Linux. ARM64's compiler is a clang on `PATH`, so there the libclang has to be MSYS2's, and PyPI's Zig, whose clang headers the x64 libclang uses, has no ARM64 wheel anyway. That is why `mise.toml` picks the libclang by platform.

## Traps

- **A gem that the app loads must stay out of the `check` group,** which the build leaves out through `BUNDLE_WITHOUT`. Add any other group of check-only gems to that variable in `ci.yml` and `macos.yml`.
- **A file that RDoculous reads at run time has to be tracked by Git,** for the app, and listed in `rdoculous.gemspec`'s `spec.files`, for the gem.
- **Never publish the gem that `gem build rdoculous.gemspec` writes.** RDoculous would run in it on the Ruby of whoever installs it, and its dependencies would be in their bundle. `gem push` refuses the gem, since its `allowed_push_host` is a server that can't exist.
- **`fledge build` fails until `bundle exec rake sources` has run,** since Fledge stops at a missing path that `fledge.kdl` lists in `ship-ignored`.
- **A move of a gem that compiles crates fails the gate** until you run `bundle exec rake notices`. Read the diff of `LICENSE-crates.txt` for each new crate's license.
- **A license text in `build/notices/` needs a name that starts with `LICENSE-`.** `reuse lint` then takes it for a license file and doesn't ask for its copyright holder, which some of the texts don't give.
- **Terms added to the app must leave MPL-2.0's rights alone.** Its section 3.2(b) allows other terms for the compiled crates only if they don't "attempt to limit or alter the recipients' rights in the Source Code Form under this License".
- **Moving Fledge can move other pins.** The Ruby in `mise.toml` follows Fledge's `outfit` pin, not its `ruby` pin, which is only the Ruby that runs Fledge's tools. The image of each Linux row in `ci.yml` follows the image that Fledge builds that runtime in. Both are in `runtime/sources.yml` of setdef/Fledge.
- **On Windows, `fledge build` needs a temporary folder with a short path.** commonmarker's Rust build writes files more than 210 characters deep under `TMPDIR`, and MinGW's dlltool can't open a path longer than 260. A short 8.3 name doesn't help, because Fledge expands it.
- **On x64 Windows, a clang on `PATH` breaks the Rust gems' build,** with an error such as `unknown type name 'uint32_t'`, as [The Windows app is built with mise's MSYS2](#the-windows-app-is-built-with-mises-msys2) explains. GitHub's runners have LLVM's, so CI takes it off `PATH`.
- **On Windows, mise-action must export nothing.** Its exports and shims give later steps a second `Path` beside `PATH`, and a command run through mise then gets Git Bash's tools, whose curl can't write to the MSYS path that `mktemp` gives. CI runs every tool through `mise x` instead.
- **On Windows, `tar` under mise is MSYS2's GNU tar,** which reads `C:\app.tar.gz` as a file on a host named `C`. Give it a relative path, or run Windows' `System32\tar.exe`.
