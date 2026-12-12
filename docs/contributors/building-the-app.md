# How RDoculous builds its app

This page is for people who change how RDoculous becomes a [Fledge](https://github.com/setdef/Fledge) app. Fledge's, mise's, and Rust's documentation say what those tools do; this page says how RDoculous uses them, and why. The commands that build the app are the "Build the app" step of `.github/workflows/ci.yml`, run after `bin/setup`.

## A separate bundle for Fledge

`build/Gemfile` holds Fledge, apart from the project's `Gemfile`, so that Fledge and its gems stay out of the app and don't hold back the app's gems.

The build sets `BUNDLE_WITHOUT=check`, so the gems that only the checks use stay out of the app. A gem that the app loads at run time must stay out of the `check` group, and a new group of check-only gems goes in `BUNDLE_WITHOUT` too.

## What ships

RDoculous keeps `fledge.kdl` empty but for the app's name, so the app holds the tracked checkout, `test/`, `tasks/`, and `docs/` included. Those files are public in the repository, so shipping them costs only their size, 146 KB in an archive of 57.7 MB.

A file that RDoculous reads at run time has to be tracked by Git, for the app, and listed in `rdoculous.gemspec`'s `spec.files`, for the gem.

## The Ruby on musl

On musl, the tests, the gate, and the build run on the Ruby of the Fledge runtime that `build/Gemfile.lock` locks, which `mise.musl.toml` installs, so they run on the Ruby that users get rather than one mise would compile.

Nothing in the project can make mise read `mise.musl.toml` for you, so a contributor on musl sets `MISE_ENV=musl`, and `bin/setup` stops on musl without it rather than let mise compile a Ruby. `bin/setup` never installs anything as root, so the Alpine packages that need root are a list, `.config/alpine-packages`, that a person or CI installs first.

## The gems' unwinder on musl

On musl, ferro-kdl's and ferro-usage_lib's Rust libraries link musl dynamically, and so need GCC's `libgcc_s.so.1`, which a stock Alpine lacks and which Fledge won't let an app rely on there. So the linker finds `.config/musl/libgcc_s.so` first, a linker script that links GCC's static unwinder in its place. Each gem carries its unwinder, and the app needs nothing on Alpine but git.

Two other ways failed:

- **Listing `libgcc_s.so.1` in `fledge.kdl`'s system libraries** would make every user on Alpine install libgcc, and Fledge refuses that list on glibc Linux.
- **`-C link-arg=-static-libgcc`** left the gems needing `libgcc_s.so.1`.

## Traps

- **The Ruby pin follows Fledge.** `mise.toml` pins the Ruby that Fledge, at the commit in `build/Gemfile`, builds its runtimes from. Move the two together.
- **A new Fledge needs its runtimes in `mise.musl.toml`.** A test fails while the version there differs from the one `build/Gemfile.lock` locks.
- **Don't remove `CARGO_PROFILE_RELEASE_STRIP=none` from `mise.toml` before the Rust pin reaches 1.98.** The gate fails on macOS 27 without it, as the comment there says.
