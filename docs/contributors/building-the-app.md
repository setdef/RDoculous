# How RDoculous builds its app

This page is for people who change how RDoculous becomes a [Fledge](https://github.com/setdef/Fledge) app. To build the app for the computer you're on, run `bin/setup` once, then, from the project's folder:

```console
$ cd build
$ mise x -- bundle install
$ BUNDLE_WITHOUT=check mise x -- bundle exec fledge build ..
```

That writes `build/dist/rdoculous-PLATFORM.tar.gz`. [README.md](../../README.md) says how a project installs and runs the app.

On Linux with musl, such as Alpine, install the packages that `.config/alpine-packages` lists first, as root, and set `MISE_ENV=musl` for every mise command, `bin/setup` included:

```console
# grep -v '^#' .config/alpine-packages | xargs apk add --no-cache
$ export MISE_ENV=musl
$ bin/setup
```

## The Ruby on musl

mise has no precompiled Ruby for musl, and would compile one from source, which would be a Ruby the app doesn't ship with. So on musl, `mise.musl.toml` installs the Ruby of the Fledge runtime that the app ships with, from the release of the Fledge that `build/Gemfile.lock` locks, by the SHA-256 that release's `SHA256SUMS` lists, and turns off mise's Ruby. The tests, the gate, and the build then run on the Ruby that the app ships with.

mise reads `mise.musl.toml` only when `MISE_ENV` lists `musl`, because nothing in the project can choose it for you: mise 2026.12.2 hangs on a project's `.miserc.toml` that asks for the C library with `libc()`. `bin/setup` stops on musl when `MISE_ENV` lacks it, since mise would otherwise start compiling a Ruby.

The packages in `.config/alpine-packages` need root to install, and `bin/setup` installs nothing as root on any system, so they're a list that a person or CI installs. The list includes Alpine's libclang, because PyPI's libclang has a wheel for musl on x86_64 only, and the wheel that `mise.toml` installs on Linux is built for glibc.

## The gems' unwinder on musl

Rust can't build the shared library that ferro-kdl and ferro-usage_lib compile to while it links musl statically, its default there, so `mise.musl.toml` has it link musl dynamically. The gems then need GCC's shared `libgcc_s.so.1`, which a stock Alpine lacks, and Fledge refuses to ship a gem that needs it: musl Linux provides only musl and zlib to an app (setdef/Fledge, `lib/fledge/linkage.rb`, `SYSTEM_LIBRARIES`).

So `mise.musl.toml` puts `.config/musl` first in the linker's search path, and its `libgcc_s.so` is a GNU ld linker script that links GCC's static unwinder, `libgcc_eh.a`, in its place, and the static `libgcc.a` after it, whose atomic helpers the unwinder calls on aarch64. Each gem carries its unwinder, and the app needs nothing on Alpine but git.

Two other ways lost:

- **Listing `libgcc_s.so.1` in `fledge.kdl`'s `linux { system-libraries }`** would make every user on Alpine install libgcc, and Fledge refuses that list on glibc Linux, where every distribution has `libgcc_s.so.1` and nothing needs it from the list. Fledge, at the commit in `build/Gemfile`, has no list for musl alone.
- **`-C link-arg=-static-libgcc`** left the gems needing `libgcc_s.so.1`.

## What ships

Fledge builds the project's folder as it is, and the app holds a copy of it. Fledge leaves out what Git ignores there, `.git`, Bundler's folders, the folder it writes the app into, and folders that hold a `CACHEDIR.TAG`, unless `ship-ignored` in `fledge.kdl` lists the file (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Keep files out of the project's copy"). RDoculous lists none, because Git tracks every file that the app needs. Fledge prints what it left out, so a build that leaves out a file the app needs shows it there.

Everything else ships, the files that Git tracks included: `test/`, `tasks/`, `docs/`, and the configuration files are in the app, 146 KB in an archive of 57.7 MB. Every one of them is public in the repository, so shipping them costs only that size. Git can't ignore a tracked file, and Fledge honors a `CACHEDIR.TAG` only for a whole folder, so tagging `docs/` or `test/` would hide them from every backup tool too.

A build from a checkout that holds untracked files that Git doesn't ignore ships those as well. CI builds each release from a clean checkout, so a release holds only tracked files.

The program is `exe/rdoculous`, which Fledge reads from `rdoculous.gemspec`, since `fledge.kdl` lists none. A file that RDoculous needs at run time must be in the checkout and not ignored, and the gemspec's `spec.files` must list it for the gem too.

## Why Fledge has a separate bundle

`build/Gemfile` holds Fledge, apart from the project's `Gemfile`, so that Fledge, `kdl`, and the gems `kdl` needs don't ship in the app and don't hold back the versions of the app's gems (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Build with Fledge from a separate Gemfile"). The app is built by the project's path from `build/`, as that guide does.

## Traps

- Fledge's gem needs Ruby 4.1, the Ruby in every Fledge runtime, so `mise.toml` pins that Ruby and the tests run on the Ruby the app ships with. Until Ruby 4.1.0's release the pin is a preview: the one that Fledge, at the commit in `build/Gemfile`, builds its runtimes from. Move the two together, to the version in that commit's `runtime/sources.yml`.
- `mise.toml` sets `CARGO_PROFILE_RELEASE_STRIP=none` for every command mise runs, `bin/setup`, the gate, and the app's build included, so Cargo keeps the debug info in the gems' Rust libraries. macOS 27's loader won't load a library that Cargo's release profile stripped when the strip leaves its string table misaligned, as it does selma's (`mis-aligned LINKEDIT string pool`; rust-lang/rust#157750). The fix (rust-lang/rust#158410) is merged for Rust 1.98.0: once `mise.toml` pins Rust 1.98 or newer, the setting can go, and the gems' libraries shrink again. Removing it before then breaks the gate on macOS 27 at the first test that loads selma.
- A new Fledge in `build/Gemfile` needs its runtimes in `mise.musl.toml` too: that release's URLs and the SHA-256s that its `SHA256SUMS` lists. A test fails while the version there differs from the one `build/Gemfile.lock` locks.
- Fledge ships every gem `bundle exec` would set up, so the build command leaves the `check` group (RuboCop, Steep, and the rest) out with `BUNDLE_WITHOUT=check`, which sets Bundler's `without` for that build alone (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Leave gem groups out"). A gem that the app loads at run time must not move into that group, and a new group of gems that only the checks use goes in `BUNDLE_WITHOUT` too, with a colon between the names.
- Fledge writes `app/.bundle/config` into the app, with the `without` setting in it. The working copy's `.gitignore` lists `.bundle/`, so a check that every file of the app is one Git doesn't ignore must skip that file.
