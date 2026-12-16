# frozen_string_literal: true

source "https://rubygems.org"

gemspec

# RDoc at an exact release: RDoculous prepends to its methods, and its tests
# fail when a move of this pin changes one of them.
gem "rdoc", "8.1.0"

gem "rake", "~> 13.0"

# etcetera depends on fiddle, and loads it only on Windows. Fledge's runtime
# carries fiddle 1.1.8 with libffi compiled into its extension, and fledge
# build ships the runtime's copy of a gem the lockfile locks at the same
# version. Any other version compiles against the system's libffi, which
# fledge build refuses to ship, so this pin follows the runtime's fiddle.
gem "fiddle", "1.1.8"

# The precompiled gems of commonmarker and selma declare Ruby older than 4.1,
# so Bundler compiles their Rust extensions from source on every platform.
gem "commonmarker", force_ruby_platform: true
gem "selma", force_ruby_platform: true

# ferro-usage_lib and ferro-kdl aren't on RubyGems.org. Bundler checks out each
# release's tag and compiles the gem's Rust extension from source.
gem "ferro-usage_lib", git: "https://github.com/setdef/Ferro", tag: "ferro-usage_lib/v0.12.0",
  glob: "gems/usage_lib/*.gemspec"
gem "ferro-kdl", git: "https://github.com/setdef/Ferro", tag: "ferro-kdl/v0.6.0",
  glob: "gems/kdl/*.gemspec"

# The gems that only the checks use.
group :check do
  gem "minitest", "~> 6.0"
  gem "simplecov", "~> 1.3"

  gem "rubocop", "~> 1.21"
  gem "rubycritic", "~> 5.0"
  gem "ostruct", "~> 0.6.3"
  gem "flog", "4.10.0"
  gem "flay", "~> 2.13"
  gem "reek", "~> 6.5"
  gem "steep"
end
