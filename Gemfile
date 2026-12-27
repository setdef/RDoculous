# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

source "https://rubygems.org"

gemspec

# RDoc at an exact release: RDoculous prepends to its methods, and its tests
# fail when a move of this pin changes one of them.
gem "rdoc", "8.1.0"

gem "rake", "~> 13.0"

# commonmarker and selma with a change of RDoculous's, for the Windows Ruby
# (docs/contributors/building-the-app.md, "RDoculous's changes to commonmarker
# and selma"). bin/setup makes these versions in vendor/cache/, and Bundler
# compiles their Rust extensions from source on every platform.
gem "commonmarker", "3.0.1.1"
gem "selma", "0.5.4.1"

# ferro-usage_lib and ferro-kdl aren't on RubyGems.org. Bundler checks out each
# release's tag and compiles the gem's Rust extension from source.
gem "ferro-usage_lib", git: "https://github.com/setdef/Ferro", tag: "ferro-usage_lib/v0.12.0",
  glob: "gems/usage_lib/*.gemspec"
gem "ferro-kdl", git: "https://github.com/setdef/Ferro", tag: "ferro-kdl/v0.6.0",
  glob: "gems/kdl/*.gemspec"

# The gems that only the checks use.
group :check do
  gem "minitest", "~> 6.0"
  gem "parallel_tests", "~> 5.10"
  gem "simplecov", "~> 1.3"

  gem "rubocop", "~> 1.21"
  gem "rubycritic", "~> 5.0"
  gem "ostruct", "~> 0.6.3"
  gem "flog", "4.10.0"
  gem "flay", "~> 2.13"
  gem "reek", "~> 6.5"
  gem "steep"
end
