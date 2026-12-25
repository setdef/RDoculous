# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "tmpdir"
require_relative "../test_helper"

class PymReleaseTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def setup = @gems = Dir.mktmpdir("rdoculous-pym-release-test-")

  def teardown = FileUtils.rm_rf(@gems)

  def test_rake_pym_runs_the_pinned_release_when_the_ruby_has_a_newer_one
    install("999.0.0")
    install("1000.0.0")

    output, status = rake_pym("999.0.0")

    assert_predicate status, :success?, output
    assert_includes output, "stand-in 999.0.0: verify"
  end

  # A Poka-Yoke Mutation that only says which release it is, as RubyGems
  # would have installed it.
  private def install(version)
    name = "pym-#{version}"
    spec = Gem::Specification.new do |it|
      it.name = "pym"
      it.version = version
      it.summary = "A gem that stands in for pym"
      it.authors = ["RDoculous"]
      it.bindir = "exe"
      it.executables = ["pym"]
    end
    FileUtils.mkdir_p([File.join(@gems, "specifications"), File.join(@gems, "gems", name, "exe")])
    File.write(File.join(@gems, "specifications", "#{name}.gemspec"), spec.to_ruby)
    File.write(File.join(@gems, "gems", name, "exe", "pym"), %(puts "stand-in #{version}: \#{ARGV.join(' ')}"\n))
  end

  # Outside the bundle of the test run, so that rake pym's unbundled
  # environment has the stand-ins too.
  private def rake_pym(version)
    Bundler.with_unbundled_env do
      environment = { "GEM_PATH" => [@gems, *Gem.path].join(File::PATH_SEPARATOR), "RDOCULOUS_PYM_VERSION" => version }
      Open3.capture2e(environment, Gem.ruby, "-S", "bundle", "exec", "rake", "pym", chdir: ROOT)
    end
  end
end
