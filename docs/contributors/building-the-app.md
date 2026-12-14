# How RDoculous builds its app

This page is for people who change how RDoculous becomes a [Fledge](https://github.com/setdef/Fledge) app. Fledge's, mise's, and Rust's documentation say what those tools do; this page says how RDoculous uses them, and why. The commands that build the app are the "Build the app" step of `.github/workflows/ci.yml`, run after `bin/setup`, and on Linux its "Build the app on glibc 2.28" step in place of that one.

## A separate bundle for Fledge

`build/Gemfile` lists Fledge, apart from the project's `Gemfile`, so that Fledge and its gems stay out of the app and don't hold back the app's gems.

The build sets `BUNDLE_WITHOUT=check`, so the gems that only the checks use stay out of the app. A gem that the app loads at run time must stay out of the `check` group, and a new group of check-only gems goes in `BUNDLE_WITHOUT` too.

## What ships

RDoculous keeps `fledge.kdl` empty but for the app's name, so the app's archive contains the tracked checkout, `test/`, `tasks/`, and `docs/` included. Those files are public in the repository, so shipping them costs only their size: in v0.4.0's `x86_64-linux` archive of 65.6 MB, they take about 83 KB compressed (checked 2026-12-12).

A file that RDoculous reads at run time has to be tracked by Git, for the app, and listed in `rdoculous.gemspec`'s `spec.files`, for the gem.

## Notices of the crates in the app's gems

Fledge puts the notices of the runtime, Ruby and what Fledge compiles into it, in the app's `notices/` folder, and leaves the app's own gems out of them (Fledge's licensing reference, "Your app's own gems"). Each gem ships its own license files in its folder. Four gems, commonmarker, selma, ferro-kdl, and ferro-usage_lib, compile Rust crates into their extensions as the app is built, and their folders hold none of those crates' licenses. `NOTICES.txt` holds them, and ships in the app's `app/` folder: each gem's crates, each with the URL of its source on crates.io, then each license text and notice once, under every crate file that holds it.

- **`rake notices` writes the file, and a test of the gate checks it.** The file changes only when one of those gems moves, so a person runs the task then, rather than each build of the app running it. Each gem's heading gives the SHA-256 of the gem's `Cargo.lock`, and `test/gate/notices_test.rb` fails when an installed gem's `Cargo.lock` differs, or when a gem with a `Cargo.lock` joins or leaves the app. The task needs cargo and the crates' sources, which a runner whose gems came from a cache doesn't have, so the gate checks the headings and doesn't write the file again.
- **A gem's crates are what its extension links.** The task asks `cargo metadata` what the extension's workspace depends on, for the target of each platform a release ships, and follows its normal dependencies. It leaves out build and dev dependencies, which only build or test the extension, and the crates of a path, such as the copy of magnus that the Ferro gems vendor, which ship in the gem's folder with their licenses.
- **`build/notices/` holds what the crates leave out.** A folder named for a crate and its version, such as `onig_sys-69.9.3`, adds its files to that crate's: Oniguruma's license, which onig_sys compiles in from its `oniguruma/` folder; the licenses of the syntaxes and themes that syntect packs into its data; and the license files that the repositories of rb-allocator, escapist, usage-lib, and usage-argv give, since those crates ship none. `REUSE.toml` says where each file came from. A file named for a notice, such as usage-lib's `NOTICE.md`, or for a copyright, goes into `NOTICES.txt` but doesn't count as a crate's license file, since such a file contains notices that go beside a license, or a link to it, rather than its text. The task stops at a crate with neither a license file nor a folder, and at a folder for a crate that no gem compiles at that version, so a move of such a crate waits until someone has read what the version it moves to compiles in.
- **Each crate's source is crates.io's,** which the gems compile unchanged, so `NOTICES.txt` gives that URL as where to get it. cssparser, cssparser-macros, selectors, and dtoa-short, which lol_html compiles into selma's extension, are under MPL-2.0, whose section 3.2(a) asks whoever distributes them compiled to say where their source is.
- **RDoculous's terms restrict no right that a component's license gives.** MIT-0, RDoculous's license, lets anyone use, change, and distribute RDoculous without any condition, so whoever has the app keeps every right that MPL-2.0 gives them in the source of its crates, as MPL-2.0's section 3.2(b) asks.

## The Linux apps are built on glibc 2.28

A project runs RDoculous on its maintainers' computers and in CI containers, many of which have a glibc older than an Ubuntu runner's, such as Debian 12's 2.36 or Ubuntu 22.04's 2.35. Fledge's Linux runtime runs on glibc 2.28 and later, but a gem that Fledge compiles from source, such as ferro-usage_lib or prism, needs the glibc of the computer it was compiled on or a newer one. Built on `ubuntu-24.04`, whose glibc is 2.39, the app needs 2.39 (Fledge 0.21.0's warnings for ferro-usage_lib 0.12.0, checked 2026-12-13).

So on Linux, CI builds the app in PyPA's `manylinux_2_28` image, AlmaLinux 8 with a newer GCC, the image Fledge builds its glibc runtimes in, and runs the built app there too, so an app that needs a newer glibc fails CI. The gate still runs on the runner, since `bin/setup` compiles gems there only for the tests, and none of them ship. The container gets a separate home, because the runner's mise folder holds gems compiled against the runner's glibc. In the container, CI runs mise's static musl build, which doesn't load glibc.

## Traps

- **A move of a gem that compiles crates fails the gate** until `bundle exec rake notices` writes `NOTICES.txt` again. Read the diff for each new crate's license. cargo downloads a crate it hasn't unpacked, so the task says so on standard error, and gives each request to crates.io 30 seconds.
- **The manylinux image follows Fledge.** Each Linux row of `ci.yml`'s `app` job lists, by digest, the image in which Fledge, at the commit in `build/Gemfile`, builds its glibc runtimes (`runtime/sources.yml` in setdef/Fledge). Move the two together.
- **The Ruby pin follows Fledge.** The Ruby in `mise.toml` is the version that Fledge's `ruby` pin lists (`runtime/sources.yml` in setdef/Fledge) at the commit in `build/Gemfile`. Move the two together. Fledge builds its Windows runtimes from that version, but its macOS and Linux runtimes contain [Outfit](https://github.com/outfit-rb)'s build of a revision of Ruby's master, whose version is `4.1.0dev`, so on those systems the app ships another Ruby 4.1 than the gate runs on. CI's "Run the app from its archive" step builds RDoculous's site with each app, so CI fails when the app's Ruby breaks that build. `mise.toml` lists the pinned Ruby twice: as `ruby` for macOS and Linux, and as `http:ruby` for Windows, where mise's `ruby` installs only RubyInstaller's builds. The Windows pin is a URL into a release of [Outfit's rubies](https://github.com/outfit-rb/builds/releases), with the archive's SHA-256, so moving the Ruby means finding the release that has rubies of that version, and changing the URL and the SHA-256 together.
