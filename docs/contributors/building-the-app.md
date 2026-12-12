# How RDoculous builds its app

This page is for people who change how RDoculous becomes a [Fledge](https://github.com/setdef/Fledge) app. To build the app for the computer you're on, run `bin/setup` once, then `mise x -- bin/build-app`, which writes `build/dist/rdoculous-PLATFORM.tar.gz`. [README.md](../../README.md) says how a project installs and runs the app.

## Why the app is built from a staging folder

Fledge copies the folder it builds into the app, and leaves out what Git ignores there, `.git`, Bundler's folders, the folder it writes the app into, and folders that hold a `CACHEDIR.TAG`, unless `ship-ignored` in `fledge.kdl` lists the file. Everything else ships, the files that Git tracks included, such as `test/`, `docs/`, and `CHANGELOG.md` (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Keep files out of the project's copy"). Git can't ignore a tracked file, and Fledge honors a `CACHEDIR.TAG` only for a whole folder, so tagging `docs/` or `test/` would hide them from every backup tool too.

`bin/build-app` instead copies into a temporary folder the files that `rdoculous.gemspec` lists in `spec.files`, and builds that folder, which is in no Git repository, so everything in it ships. The gemspec is the one list of what ships: a gem built from it holds the same files, so a file that RDoculous needs at run time and the gemspec lacks fails there as well, and the fix is in the gemspec. The copy follows links, so the staging folder holds files and never a link into the working copy.

Fledge reads four more files beside those, so the script copies them too:

- `Gemfile` and `Gemfile.lock`, which list the gems Fledge ships (`Gemfile` has `gemspec`, so Bundler needs `rdoculous.gemspec` as well);
- `fledge.kdl`, the app's settings;
- `rdoculous.gemspec`, which Fledge reads for the program to run, `exe/rdoculous`, since `fledge.kdl` lists none.

## Why Fledge has a separate bundle

`build/Gemfile` holds Fledge, apart from the project's `Gemfile`, so that Fledge, `kdl`, and the gems `kdl` needs don't ship in the app and don't hold back the versions of the app's gems (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Build with Fledge from a separate Gemfile"). The script builds the staging folder by its path from `build/`, as that guide does.

## Traps

- Fledge's gem needs Ruby 4.1, the Ruby in every Fledge runtime, so `mise.toml` pins that Ruby and the tests run on the Ruby the app ships with. Until Ruby 4.1.0's release the pin is a preview: the one that Fledge, at the commit in `build/Gemfile`, builds its runtimes from. Move the two together, to the version in that commit's `runtime/sources.yml`.
- Fledge ships every gem `bundle exec` would set up, so the script leaves the `check` group (RuboCop, Steep, and the rest) out with `BUNDLE_WITHOUT=check`, which sets Bundler's `without` for that build alone (setdef/Fledge, `docs/how-to/smaller-apps.md`, "Leave gem groups out"). A gem that the app loads at run time must not move into that group, and a new group of gems that only the checks use needs naming in `BUNDLE_WITHOUT` too, with a colon between the names.
- Fledge writes `app/.bundle/config` into the app, with the `without` setting in it. The working copy's `.gitignore` lists `.bundle/`, so a check that every file of the app is one Git doesn't ignore must skip that file.
