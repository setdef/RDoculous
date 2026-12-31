<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to install RDoculous

RDoculous is an app with a Ruby and RDoc inside, so [it doesn't run on your project's Ruby, or bring RDoc into its bundle](../explanation/which-rdoc.md#why-not-the-rdoc-in-your-bundle), however you install it.

Check first that [RDoculous runs on your system](#systems-that-rdoculous-runs-on). Then choose how to install it:

| You want | Go to |
| - | - |
| RDoculous on your computer, for any project | [With `gem install`](#with-gem-install) |
| One version for everyone on a project, and for its CI | [In your project's `Gemfile`](#in-your-projects-gemfile), or [`mise.toml`](#if-your-project-uses-mise) |
| To install it without RubyGems | [From an archive](#from-an-archive) |

## Systems that RDoculous runs on

- Linux on x86_64, with glibc 2.28 or later
- Linux on ARM64, with glibc 2.39 or later
- macOS 26 or later, on Apple silicon
- Windows 11 or later, on x64 or ARM64

`ldd --version` prints your glibc version. Debian 10 has 2.28, and Ubuntu 24.04 has 2.39. Alpine and other systems with musl can't run RDoculous, and neither can a Mac with an Intel processor.

RDoculous also needs [Git](https://git-scm.com/) on your `PATH`.

## With `gem install`

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install rdoculous
```
<!-- SPDX-SnippetEnd -->

With the Ruby that comes with macOS or a Linux distribution, write `sudo gem install rdoculous`.

This takes RubyGems 3.2.3 or later on Linux, and Ruby 3.1 or later on Windows. `gem --version` prints the version of RubyGems. If yours are older, install RDoculous [from an archive](#from-an-archive).

If you switch between Rubies, `gem` installs RDoculous for the one that you're using. Run the command again with each of the others, or use an archive, which works with all of them.

## In your project's `Gemfile`

First, check each computer that runs Bundler in the project, CI runners included:

- **On Linux, it needs RubyGems 3.3.21 or later.** Ubuntu 22.04, Debian 12, and AlmaLinux 9 come with an older one. [Fledge's guide](https://github.com/setdef/Fledge/blob/v0.37.1/docs/how-to/packages.md#update-rubygems-on-glibc) has the commands that update it.
- **On Windows, it needs Windows 11 or later, and Ruby 3.1 or later.**
- **On Alpine, or another system that RDoculous has no build for,** `bundle install` stops, unless it leaves out the `development` group, as on a server with `BUNDLE_WITHOUT=development`.

1. Add RDoculous to the `Gemfile`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   bundle add rdoculous --strict --group development
   ```
   <!-- SPDX-SnippetEnd -->

   With `--strict`, Bundler writes the exact version. Keep it, since [another version can change every page of your site](../explanation/which-rdoc.md#what-it-means-for-you).

2. If you commit `Gemfile.lock`, add the systems that you, your team, and your CI use, such as these:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   bundle lock --add-platform x86_64-linux arm64-darwin x64-mingw-ucrt
   ```
   <!-- SPDX-SnippetEnd -->

   ARM64 Linux is `aarch64-linux`, and Windows on ARM64 is `aarch64-mingw-ucrt`. Without this step, `bundle install` can work on your computer and stop on another, or in CI. Then commit both files.

3. Start RDoculous through Bundler:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   bundle exec rdoculous build
   ```
   <!-- SPDX-SnippetEnd -->

   Wherever these docs have `rdoculous`, write `bundle exec rdoculous`.

## If your project uses mise

Add RDoculous to the project's `mise.toml`, with [the version you want](https://github.com/setdef/RDoculous/releases):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```toml
[tools."github:setdef/RDoculous"]
version = "0.17.4"
strip_components = 1
bin_path = "."

[tools."github:setdef/RDoculous".platforms]
linux-x64 = { asset_pattern = "rdoculous-x86_64-linux.tar.gz" }
linux-arm64 = { asset_pattern = "rdoculous-aarch64-linux.tar.gz" }
macos-arm64 = { asset_pattern = "rdoculous-arm64-darwin.tar.gz" }
windows-x64 = { asset_pattern = "rdoculous-x64-mingw-ucrt.zip" }
windows-arm64 = { asset_pattern = "rdoculous-aarch64-mingw-ucrt.zip" }
```
<!-- SPDX-SnippetEnd -->

Then run `mise install`. Everyone on the project gets the same version, on any of these systems. [mise](https://mise.jdx.dev/) downloads the archive, checks it, and puts `rdoculous` on your `PATH`.

## From an archive

You don't need Ruby for this. Each archive is in [the latest release](https://github.com/setdef/RDoculous/releases/latest).

### On Linux or macOS

1. Download the archive and the checksums. In every command here, write `aarch64-linux` for `x86_64-linux` on ARM64 Linux, and `arm64-darwin` on macOS.

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   curl --location --remote-name-all https://github.com/setdef/RDoculous/releases/latest/download/{rdoculous-x86_64-linux.tar.gz,SHA256SUMS}
   ```
   <!-- SPDX-SnippetEnd -->

2. Check the archive. The command prints `rdoculous-x86_64-linux.tar.gz: OK`. On macOS, write `shasum -a 256` for `sha256sum`.

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   sha256sum --check --ignore-missing SHA256SUMS
   ```
   <!-- SPDX-SnippetEnd -->

3. Unpack it where you keep such apps, and link its command into a folder on your `PATH`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   mkdir -p ~/.local/opt ~/.local/bin
   tar -xzf rdoculous-x86_64-linux.tar.gz -C ~/.local/opt
   ln -sf ~/.local/opt/rdoculous-x86_64-linux/rdoculous ~/.local/bin/rdoculous
   ```
   <!-- SPDX-SnippetEnd -->

   Keep the unpacked folder whole: the command needs the files beside it.

4. If your shell doesn't find `rdoculous`, put `~/.local/bin` on your `PATH`, as a new Mac needs. In zsh, the shell of macOS, add this line to `~/.zshrc` and open a new terminal:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   export PATH="$HOME/.local/bin:$PATH"
   ```
   <!-- SPDX-SnippetEnd -->

If you download the archive for macOS in a web browser instead, macOS ends `rdoculous` before it prints anything, because the browser marks what it downloads. Take the mark off the unpacked folder:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
xattr -dr com.apple.quarantine ~/.local/opt/rdoculous-arm64-darwin
```
<!-- SPDX-SnippetEnd -->

### On Windows

In PowerShell:

1. Download the archive and the checksums. On ARM64, write `aarch64` for `x64` in every command here.

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```powershell
   $release = "https://github.com/setdef/RDoculous/releases/latest/download"
   Invoke-WebRequest "$release/rdoculous-x64-mingw-ucrt.zip" -OutFile rdoculous-x64-mingw-ucrt.zip
   Invoke-WebRequest "$release/SHA256SUMS" -OutFile SHA256SUMS
   ```
   <!-- SPDX-SnippetEnd -->

2. Check the archive. The command prints `True`.

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```powershell
   (Select-String "rdoculous-x64-mingw-ucrt.zip" SHA256SUMS).Line.StartsWith((Get-FileHash rdoculous-x64-mingw-ucrt.zip).Hash.ToLower())
   ```
   <!-- SPDX-SnippetEnd -->

3. Unpack it, and add its folder to your `Path`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```powershell
   Expand-Archive rdoculous-x64-mingw-ucrt.zip -DestinationPath "$env:LOCALAPPDATA\Programs"
   $path = [Environment]::GetEnvironmentVariable("Path", "User")
   [Environment]::SetEnvironmentVariable("Path", "$path;$env:LOCALAPPDATA\Programs\rdoculous-x64-mingw-ucrt", "User")
   ```
   <!-- SPDX-SnippetEnd -->

4. Open a new PowerShell window, so that it reads the new `Path`.

## Check the installation

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
rdoculous --version
```
<!-- SPDX-SnippetEnd -->

It prints the version, such as `rdoculous 0.17.4`.

## If the installation fails

- **"rdoculous … wasn't installed":** the message gives your computer's platform. If your system is one that [RDoculous runs on](#systems-that-rdoculous-runs-on), your project's `Gemfile.lock` lacks it. Run the two `bundle` commands in the message, and commit `Gemfile.lock`. If `bundle install` still stops, run `bundle config unset force_ruby_platform`. On Windows, a Ruby older than 3.1 gets this message too: use a later one, or [an archive](#from-an-archive).
- **"MSYS2 could not be found" on Windows:** the cause is the same, and MSYS2 doesn't help.
- **"could not load", with a version of glibc:** your Linux has an older glibc than RDoculous needs. RubyGems installs the gem there, and the app can't start. Use a system with a later one.
- **"Could not download gem", with an address that ends in `linux.gem`, or "Your bundle is locked to rdoculous":** RubyGems is too old for a project with RDoculous in its `Gemfile`. [Fledge's guide](https://github.com/setdef/Fledge/blob/v0.37.1/docs/how-to/packages.md#with-an-older-rubygems-on-linux) says how to update it, and how to repair a `Gemfile.lock` that it changed.
- **"rdoculous is not currently included in the bundle", or "command not found: rdoculous" from Bundler:** Bundler read a `Gemfile` without RDoculous. It takes the nearest one, from the folder that you're in and up.

## Update or remove RDoculous

A later RDoculous can [change how every page of your site looks](../explanation/which-rdoc.md#what-it-means-for-you), old releases' pages included. [Build the site and look at it](check-your-docs.md#look-at-the-site-on-your-computer) before you publish with that version.

| Installed | To update | To remove |
| - | - | - |
| With `gem install` | `gem update rdoculous`, then `gem cleanup rdoculous` to delete the old version | `gem uninstall rdoculous` |
| In a `Gemfile` | Change the version there to [a later one](https://rubygems.org/gems/rdoculous), and run `bundle install` | `bundle remove rdoculous` |
| With mise | Change `version` in `mise.toml`, and run `mise install` | `mise unuse github:setdef/RDoculous` |
| From an archive | Delete the unpacked folder, and install again. On Windows, run only the first line of step 3, since the folder is already on your `Path`. | Delete the folder and the link, or take the folder off your `Path` |

RDoculous leaves nothing outside the folder that it's installed in, except the sites that you build.
