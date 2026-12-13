# frozen_string_literal: true

require "open3"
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

  def test_runs_the_installer_of_poka_yoke_mutation_with_bash
    setup_with

    assert_includes mise_calls, "x -- bash bin/install-pym"
  end

  private def mise_calls = File.readlines(File.join(@bin, "mise.log"), chomp: true)

  private def stub(name, script)
    path = File.join(@bin, name)
    File.write(path, "#!/bin/sh\n#{script}")
    File.chmod(0o755, path)
  end

  private def setup_with
    environment = { "PATH" => "#{@bin}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}" }
    Open3.capture2e(environment, "bash", File.join(ROOT, "bin/setup"), chdir: ROOT)
  end
end
