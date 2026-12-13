# How RDoculous builds its app

This page is for people who change how RDoculous becomes a [Fledge](https://github.com/setdef/Fledge) app. Fledge's, mise's, and Rust's documentation say what those tools do; this page says how RDoculous uses them, and why. The commands that build the app are the "Build the app" step of `.github/workflows/ci.yml`, run after `bin/setup`.

## A separate bundle for Fledge

`build/Gemfile` lists Fledge, apart from the project's `Gemfile`, so that Fledge and its gems stay out of the app and don't hold back the app's gems.

The build sets `BUNDLE_WITHOUT=check`, so the gems that only the checks use stay out of the app. A gem that the app loads at run time must stay out of the `check` group, and a new group of check-only gems goes in `BUNDLE_WITHOUT` too.

## What ships

RDoculous keeps `fledge.kdl` empty but for the app's name, so the app's archive contains the tracked checkout, `test/`, `tasks/`, and `docs/` included. Those files are public in the repository, so shipping them costs only their size: in v0.4.0's `x86_64-linux` archive of 65.6 MB, they take about 83 KB compressed (checked 2026-12-12).

A file that RDoculous reads at run time has to be tracked by Git, for the app, and listed in `rdoculous.gemspec`'s `spec.files`, for the gem.

## Traps

- **The Ruby pin follows Fledge.** The Ruby in `mise.toml` is the one that Fledge, at the commit in `build/Gemfile`, builds its runtimes from. Move the two together. `mise.toml` lists that Ruby twice: as `ruby` for macOS and Linux, and as `http:ruby` for Windows, where mise's `ruby` installs only RubyInstaller's builds. The Windows pin is a URL into a release of [Outfit's rubies](https://github.com/outfit-rb/builds/releases), with the archive's SHA-256, so moving the Ruby means finding the release that has rubies of that version, and changing the URL and the SHA-256 together.
