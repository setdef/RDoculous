<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to install RDoculous

RDoculous is an app that brings its own Ruby and RDoc, so it doesn't touch your project's Ruby or bundle. It needs [Git](https://git-scm.com/) on your `PATH`.

Find the archive for your system. Each one is in [the latest release](https://github.com/setdef/RDoculous/releases/latest):

| System | Archive |
| - | - |
| Linux on x86_64, with glibc 2.28 or later | `rdoculous-x86_64-linux.tar.gz` |
| Linux on ARM64, with glibc 2.39 or later | `rdoculous-aarch64-linux.tar.gz` |
| macOS 26 or later, on Apple silicon | `rdoculous-arm64-darwin.tar.gz` |
| Windows on x64 | `rdoculous-x64-mingw-ucrt.zip` |
| Windows on ARM64 | `rdoculous-aarch64-mingw-ucrt.zip` |

`ldd --version` prints your glibc version. Debian 10 has 2.28, and Ubuntu 24.04 has 2.39. Alpine and other systems with musl can't run RDoculous, and neither can a Mac with an Intel processor.

## If your project uses mise

Add RDoculous to the project's `mise.toml`, with [the version you want](https://github.com/setdef/RDoculous/releases):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```toml
[tools."github:setdef/RDoculous"]
version = "0.17.2"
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

## On Linux or macOS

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

## On Windows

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

It prints the version, such as `rdoculous 0.17.2`.

## Update or remove RDoculous

To update, delete the unpacked folder and install again. On Windows, run only the first line of step 3, since the folder is already on your `Path`. To remove RDoculous, delete the folder and the link, or take the folder off your `Path`. RDoculous keeps nothing else on your computer.

A later RDoculous can [change how every page of your site looks](../explanation/which-rdoc.md#what-it-means-for-you), old releases' pages included. Build the site and look at it before you publish with that version.
