# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "rdoculous"
  # The version lib/rdoculous/version.rb gives, read with a pattern so that
  # Bundler's load of this file doesn't load lib/, before the tests measure
  # its coverage.
  spec.version = File.read(File.expand_path("lib/rdoculous/version.rb", __dir__))[/VERSION = "([^"]+)"/, 1]
  spec.authors = ["Kerrick Long"]
  spec.summary = "Build a Ruby project's docs site with RDoc"
  # Fledge takes the homepage and these links for the page of the app's gem.
  # It has no link for the documentation, so that is the homepage.
  spec.homepage = "https://rdoculous.setdef.com/docs/"
  spec.metadata["source_code_uri"] = "https://github.com/setdef/RDoculous"
  spec.metadata["changelog_uri"] = "https://github.com/setdef/RDoculous/blob/trunk/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "https://forum.setdef.com/c/rdoculous"
  # Most of the code is under the first. Each file's license is in its header or in REUSE.toml.
  spec.licenses = ["AGPL-3.0-or-later", "MIT", "MIT-0"]

  # The Gemfile and the build of the app read this file, and nobody publishes the
  # gem that `gem build` writes from it (docs/contributors/building-the-app.md).
  # gem push refuses it for any server but this one, which can't exist.
  spec.metadata["allowed_push_host"] = "https://nobody-publishes-this-gem.invalid"

  spec.required_ruby_version = ">= 4.0"

  spec.files = Dir["exe/*", "lib/**/*.{rb,erb,rhtml,css,js,mjs}", "lib/rdoculous/theme/{aliki,rdoculous}-license.txt", "lib/rdoculous/libraries/mermaid/THIRD_PARTY_NOTICES", "lib/rdoculous/libraries/*/licenses/**/*{LICENSE,License,license}*", "sig/**/*.rbs", "rdoculous.usage.kdl", "rdoculous.schema.kdl", "CHANGELOG.md", "REUSE.toml", "LICENSES/*.txt"].select { File.file?(it) }
  spec.bindir = "exe"
  spec.executables = ["rdoculous"]
  spec.require_paths = ["lib"]

  # RDoculous prepends to RDoc's methods, and its tests fail when a move of
  # this version changes one of them.
  spec.add_dependency "rdoc", "8.1.0"
  # Parses a project's settings file, .config/rdoculous/config.kdl, and the
  # schema it is checked against. Neither this gem nor ferro-usage_lib is on
  # RubyGems.org, so the Gemfile names each release's tag on GitHub. Before
  # 1.0.0 a minor release can break their APIs, so each requirement stops
  # before the next minor release.
  spec.add_dependency "ferro-kdl", "~> 0.6.0"
  # Reads RDoculous' command line, and writes its --help, from
  # rdoculous.usage.kdl at run time.
  spec.add_dependency "ferro-usage_lib", "~> 0.12.0"
  # Renders each Markdown file of a version with comrak, the GitHub Flavored
  # Markdown converter that turns on GitHub's documented extensions.
  spec.add_dependency "commonmarker", "~> 3.0"
  # Cleans each Markdown page of the HTML that GitHub strips: html-pipeline
  # gives the allowlist, and selma, a wrapper of lol-html, applies it. selma
  # also reads the tags of each page, for the link check and for copying the
  # files that pages link to, and the text of each page's title.
  spec.add_dependency "html-pipeline", "~> 3.2"
  spec.add_dependency "selma", "~> 0.5"
  # Parses each Ruby file that gets a page showing its source, to find the
  # comment that leads it. RDoc depends on it too, so the app gains no gem.
  spec.add_dependency "prism", "~> 2.3"
  # Humanizes a folder's name and a source file's name for their anchor
  # text in the sidebar, and a section's or group's pattern for its title.
  # It has no dependencies.
  spec.add_dependency "dry-inflector", "~> 1.3"
  # Loads each file of lib/ by the constant it defines, so no list of
  # requires keeps the order in which they load. html-pipeline depends on
  # it too, so the app gains no gem.
  spec.add_dependency "zeitwerk", "~> 2.8"
end
