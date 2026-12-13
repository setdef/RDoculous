# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "../test_helper"

# On a computer whose C library is musl, mise reads mise.musl.toml only when
# MISE_ENV lists musl, and without it would compile a Ruby that the app doesn't
# ship with, so bin/setup stops first. Each test runs bin/setup with an ldd and
# a mise of its own first on PATH.
class SetupTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  MUSL_LDD = "echo 'musl libc (x86_64)' >&2\nexit 1\n"
  GLIBC_LDD = "echo 'ldd (GNU libc) 2.39'\n"

  def setup
    @bin = Dir.mktmpdir("rdoculous-setup-test-")
    stub("mise", %(echo "$*" >> "#{@bin}/mise.log"\n))
  end

  def teardown = FileUtils.rm_rf(@bin)

  def test_stops_on_musl_when_mise_env_lacks_musl
    output, status = setup_with(MUSL_LDD, "MISE_ENV" => nil)

    refute_predicate status, :success?
    assert_includes output, "set MISE_ENV=musl"
    refute_path_exists File.join(@bin, "mise.log")
  end

  def test_installs_on_musl_when_mise_env_lists_musl
    _, status = setup_with(MUSL_LDD, "MISE_ENV" => "ci,musl")

    assert_predicate status, :success?
    assert_includes File.readlines(File.join(@bin, "mise.log"), chomp: true), "install"
  end

  def test_installs_on_glibc_with_no_mise_env
    _, status = setup_with(GLIBC_LDD, "MISE_ENV" => nil)

    assert_predicate status, :success?
  end

  def test_installs_pre_commit_with_pip_so_that_no_mise_backend_must_find_uv_first
    setup_with(GLIBC_LDD, "MISE_ENV" => nil)

    pip_install = File.readlines(File.join(@bin, "mise.log"), chomp: true).grep(/\Ax -- pip install /)

    assert_match(/pre-commit==\d+\.\d+\.\d+/, pip_install.join(" "))
  end

  private def stub(name, script)
    path = File.join(@bin, name)
    File.write(path, "#!/bin/sh\n#{script}")
    File.chmod(0o755, path)
  end

  private def setup_with(ldd, env)
    stub("ldd", ldd)
    environment = env.merge("PATH" => "#{@bin}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}")
    Open3.capture2e(environment, File.join(ROOT, "bin/setup"), chdir: ROOT)
  end
end
