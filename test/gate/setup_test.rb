# frozen_string_literal: true

require "open3"
require "rubygems/package"
require "tmpdir"
require_relative "../test_helper"

# Each test runs bin/setup with a mise of its own first on PATH, which records
# its arguments, so the tests neither install a tool nor change the checkout's
# git hooks.
class SetupTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def setup
    @bin = Dir.mktmpdir("rdoculous-setup-test-")
    stub("mise", %(echo "$*" >> "#{@bin}/mise.log"\n))
  end

  def teardown = FileUtils.rm_rf(@bin)

  def test_installs_what_mise_toml_pins
    _, status = setup_with

    assert_predicate status, :success?
    assert_includes mise_calls, "install"
  end

  def test_installs_pre_commit_with_pip
    setup_with

    assert_match(/pre-commit==\d+\.\d+\.\d+/, mise_calls.grep(/\Ax -- pip install /).join(" "))
  end

  def test_installs_the_gem_of_poka_yoke_mutation_with_the_ruby_of_mise
    setup_with

    call = mise_calls.join("\n")
    assert_match(/^x -- bash -c /, call)
    assert_includes call, "Gem::GemRunner.new.run(ARGV)"
    assert_includes call, "install --local --no-document"
  end

  def test_fails_where_poka_yoke_mutation_has_no_gem
    run_installs_in_place
    output, status = setup_with

    refute_predicate status, :success?
    assert_includes output, "Poka-Yoke Mutation has no gem for the platform"
  end

  def test_installs_the_gem_once
    run_installs_in_place
    gem_file = build_gem("pym", "0.2.0")
    # The new GEM_HOME has no gems for the test run's Bundler to load.
    environment = {
      "RDOCULOUS_PYM_GEM" => gem_file,
      "GEM_HOME" => @bin,
      "GEM_PATH" => @bin,
      "RUBYOPT" => nil,
      "RUBYLIB" => nil,
    }

    output, status = setup_with(environment)
    assert_predicate status, :success?, output
    installed = File.join(@bin, "specifications", "pym-0.2.0.gemspec")
    assert_path_exists installed
    stamp = File.mtime(installed)
    sleep 0.05

    assert_predicate setup_with(environment).last, :success?
    assert_equal stamp, File.mtime(installed)
  end

  private def mise_calls = File.readlines(File.join(@bin, "mise.log"), chomp: true)

  private def stub(name, script)
    path = File.join(@bin, name)
    File.write(path, "#!/bin/sh\n#{script}")
    File.chmod(0o755, path)
  end

  # Makes the stub of mise run the command that bin/setup gives it for
  # installing Poka-Yoke Mutation, as mise does under its own environment.
  private def run_installs_in_place
    stub("mise", <<~SH)
      echo "$*" >> "#{@bin}/mise.log"
      if [ "$1 $3 $4" = "x bash -c" ]; then
        shift 2
        "$@"
      fi
    SH
  end

  private def build_gem(name, version)
    spec = Gem::Specification.new do |it|
      it.name = name
      it.version = version
      it.summary = "A gem that stands in for #{name}"
      it.authors = ["RDoculous"]
    end
    gem_file = File.join(@bin, name)
    Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { Gem::Package.build(spec, true, false, gem_file) }
    gem_file
  end

  private def setup_with(extra = {})
    # mise sets RDOCULOUS_PYM_GEM where the tests run, so each test says where it is.
    environment = { "PATH" => "#{@bin}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}", "RDOCULOUS_PYM_GEM" => nil }.merge(extra)
    Open3.capture2e(environment, "bash", File.join(ROOT, "bin/setup"), chdir: ROOT)
  end
end
