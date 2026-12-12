# How RDoculous builds its app

This page is for people who change how RDoculous becomes a [Fledge](https://github.com/setdef/Fledge) app. To build the app for the computer you're on, run `bin/setup` once, then, from the project's folder:

```console
$ cd build
$ mise x -- bundle install
$ BUNDLE_WITHOUT=check mise x -- bundle exec fledge build ..
```

That writes `build/dist/rdoculous-PLATFORM.tar.gz`. [README.md](../../README.md) says how a project installs and runs the app.

## What ships

Fledge builds the project's folder as it is, and the app holds a copy of it. Fledge leaves out what Git ignores there, `.git`, Bundler's folders, the folder it writes the app into, and folders that hold a `CACHEDIR.TAG`, unless `ship-ignored` in `fledge.kdl` lists the file (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Keep files out of the project's copy"). RDoculous lists none, because Git tracks every file that the app needs. Fledge prints what it left out, so a build that leaves out a file the app needs shows it there.

Everything else ships, the files that Git tracks included: `test/`, `tasks/`, `docs/`, and the configuration files are in the app, 146 KB in an archive of 57.7 MB. Every one of them is public in the repository, so shipping them costs only that size. Git can't ignore a tracked file, and Fledge honors a `CACHEDIR.TAG` only for a whole folder, so tagging `docs/` or `test/` would hide them from every backup tool too.

A build from a checkout that holds untracked files that Git doesn't ignore ships those as well. CI builds each release from a clean checkout, so a release holds only tracked files.

The program is `exe/rdoculous`, which Fledge reads from `rdoculous.gemspec`, since `fledge.kdl` lists none. A file that RDoculous needs at run time must be in the checkout and not ignored, and the gemspec's `spec.files` must list it for the gem too.

## Why Fledge has a separate bundle

`build/Gemfile` holds Fledge, apart from the project's `Gemfile`, so that Fledge, `kdl`, and the gems `kdl` needs don't ship in the app and don't hold back the versions of the app's gems (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Build with Fledge from a separate Gemfile"). The app is built by the project's path from `build/`, as that guide does.

## Traps

- Fledge's gem needs Ruby 4.1, the Ruby in every Fledge runtime, so `mise.toml` pins that Ruby and the tests run on the Ruby the app ships with. Until Ruby 4.1.0's release the pin is a preview: the one that Fledge, at the commit in `build/Gemfile`, builds its runtimes from. Move the two together, to the version in that commit's `runtime/sources.yml`.
- Fledge ships every gem `bundle exec` would set up, so the build command leaves the `check` group (RuboCop, Steep, and the rest) out with `BUNDLE_WITHOUT=check`, which sets Bundler's `without` for that build alone (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Leave gem groups out"). A gem that the app loads at run time must not move into that group, and a new group of gems that only the checks use goes in `BUNDLE_WITHOUT` too, with a colon between the names.
- Fledge writes `app/.bundle/config` into the app, with the `without` setting in it. The working copy's `.gitignore` lists `.bundle/`, so a check that every file of the app is one Git doesn't ignore must skip that file.
