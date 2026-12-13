# How RDoculous builds its app

This page is for people who change how RDoculous becomes a [Fledge](https://github.com/setdef/Fledge) app. Fledge's, mise's, and Rust's documentation say what those tools do; this page says how RDoculous uses them, and why. The commands that build the app are the "Build the app" step of `.github/workflows/ci.yml`, run after `bin/setup`, and on Linux its "Build the app on glibc 2.28" step in place of that one.

## A separate bundle for Fledge

`build/Gemfile` lists Fledge, apart from the project's `Gemfile`, so that Fledge and its gems stay out of the app and don't hold back the app's gems.

The build sets `BUNDLE_WITHOUT=check`, so the gems that only the checks use stay out of the app. A gem that the app loads at run time must stay out of the `check` group, and a new group of check-only gems goes in `BUNDLE_WITHOUT` too.

## What ships

RDoculous keeps `fledge.kdl` empty but for the app's name, so the app's archive contains the tracked checkout, `test/`, `tasks/`, and `docs/` included. Those files are public in the repository, so shipping them costs only their size: in v0.4.0's `x86_64-linux` archive of 65.6 MB, they take about 83 KB compressed (checked 2026-12-12).

A file that RDoculous reads at run time has to be tracked by Git, for the app, and listed in `rdoculous.gemspec`'s `spec.files`, for the gem.

## The Linux apps are built on glibc 2.28

A project runs RDoculous on its maintainers' computers and in CI containers, many of which have a glibc older than an Ubuntu runner's, such as Debian 12's 2.36 or Ubuntu 22.04's 2.35. Fledge's Linux runtime runs on glibc 2.28 and later, but a gem that Fledge compiles from source, such as ferro-usage_lib or prism, needs the glibc of the computer it was compiled on or a newer one. Built on `ubuntu-24.04`, whose glibc is 2.39, the app needs 2.39 (Fledge 0.21.0's warnings for ferro-usage_lib 0.12.0, checked 2026-12-13).

So on Linux, CI builds the app in PyPA's `manylinux_2_28` image, AlmaLinux 8 with a newer GCC, the image Fledge builds its glibc runtimes in, and runs the built app there too, so an app that needs a newer glibc fails CI. The gate still runs on the runner, since `bin/setup` compiles gems there only for the tests, and none of them ship. The container gets a separate home, because the runner's mise folder holds gems compiled against the runner's glibc. In the container, CI runs mise's static musl build, which doesn't load glibc.

## Traps

- **The manylinux image follows Fledge.** Each Linux row of `ci.yml`'s `app` job lists, by digest, the image in which Fledge, at the commit in `build/Gemfile`, builds its glibc runtimes (`runtime/sources.yml` in setdef/Fledge). Move the two together.
- **The Ruby pin follows Fledge.** The Ruby in `mise.toml` is the version that Fledge's `ruby` pin lists (`runtime/sources.yml` in setdef/Fledge) at the commit in `build/Gemfile`. Move the two together. Fledge builds its Windows runtimes from that version, but its macOS and Linux runtimes contain [Outfit](https://github.com/outfit-rb)'s build of a revision of Ruby's master, whose version is `4.1.0dev`, so on those systems the app ships another Ruby 4.1 than the gate runs on. CI's "Run the app from its archive" step builds RDoculous's site with each app, so CI fails when the app's Ruby breaks that build. `mise.toml` lists the pinned Ruby twice: as `ruby` for macOS and Linux, and as `http:ruby` for Windows, where mise's `ruby` installs only RubyInstaller's builds. The Windows pin is a URL into a release of [Outfit's rubies](https://github.com/outfit-rb/builds/releases), with the archive's SHA-256, so moving the Ruby means finding the release that has rubies of that version, and changing the URL and the SHA-256 together.
