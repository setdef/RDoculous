# frozen_string_literal: true

require "digest"
require "fileutils"
require "open3"
require "rbconfig"
require "tmpdir"
require "yaml"
require_relative "../test_helper"

# The workflow that projects call installs the app of the release it found,
# checked against the release's SHA256SUMS, and then runs it. Each test runs
# those steps as YAML parses them and as GitHub runs a bash step, with a curl
# that serves the release's files from a folder, and a sha256sum that checks
# them as `sha256sum -c` does, since macOS has no sha256sum.
class GitHubPagesInstallTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/github-pages.yml", __dir__))
  CI = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__))
  STEPS = WORKFLOW.dig("jobs", "build", "steps")
  INSTALL = STEPS.find { it["name"]&.start_with?("Install RDoculous") }
  BUILD = STEPS.find { it["name"] == "Build the site" }
  ARCHIVE = "rdoculous-x86_64-linux.tar.gz"
  OTHER_ARCHIVE = "rdoculous-arm64-darwin.tar.gz"

  CURL = <<~SH
    #!/bin/sh
    echo "$@" >>"$FIXTURES/curl-calls"
    while [ $# -gt 0 ]; do
      [ "$1" = --remote-name ] && { cp "$FIXTURES/$(basename "$2")" . || exit 22; shift; }
      shift
    done
  SH

  SHA256SUM = <<~RUBY
    #!#{RbConfig.ruby}
    require "digest"
    abort "usage: sha256sum -c FILE" unless ARGV.first == "-c"
    results = File.readlines(ARGV.last, chomp: true).map do |line|
      sum, name = line.split("  ", 2)
      ok = File.file?(name) && Digest::SHA256.file(name).hexdigest == sum
      puts "\#{name}: \#{ok ? 'OK' : 'FAILED'}"
      ok
    end
    exit(results.all? && !results.empty? ? 0 : 1)
  RUBY

  def setup
    @folder = Dir.mktmpdir("rdoculous-install-test-")
    @fixtures = File.join(@folder, "fixtures")
    @temp = File.join(@folder, "runner-temp")
    FileUtils.mkdir_p([@fixtures, @temp, File.join(@folder, "bin")])
    write_executable(File.join(@folder, "bin", "curl"), CURL)
    write_executable(File.join(@folder, "bin", "sha256sum"), SHA256SUM)
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_installs_the_app_that_the_release_checksum_lists
    serve_release

    output, status = run_install

    assert_predicate status, :success?, output
    assert_includes output, "Downloading https://github.com/setdef/RDoculous/releases/download/v0.2.0/#{ARCHIVE}"
    assert_path_exists File.join(@temp, "rdoculous-x86_64-linux", "rdoculous")
  end

  def test_asks_for_the_release_over_https_and_gives_each_download_a_time_limit
    serve_release

    run_install

    calls = File.read(File.join(@fixtures, "curl-calls"))

    assert_includes calls, "--remote-name https://github.com/setdef/RDoculous/releases/download/v0.2.0/#{ARCHIVE}"
    assert_includes calls, "--remote-name https://github.com/setdef/RDoculous/releases/download/v0.2.0/SHA256SUMS"
    assert_match(/--fail .*--max-time \d+ /, calls)
  end

  def test_stops_when_the_archive_is_not_the_one_the_release_lists
    serve_release(listed: "0" * 64)

    output, status = run_install

    refute_predicate status, :success?
    assert_includes output, "#{ARCHIVE}: FAILED"
    refute_path_exists File.join(@temp, "rdoculous-x86_64-linux")
  end

  def test_stops_when_the_release_lists_no_checksum_for_the_archive
    serve_release
    File.write(File.join(@fixtures, "SHA256SUMS"), "#{'1' * 64}  #{OTHER_ARCHIVE}\n")

    _, status = run_install

    refute_predicate status, :success?
    refute_path_exists File.join(@temp, "rdoculous-x86_64-linux")
  end

  def test_stops_when_the_release_has_no_such_archive
    _, status = run_install

    refute_predicate status, :success?
  end

  def test_builds_the_site_with_the_app_it_installed
    serve_release
    run_install
    File.write(File.join(@fixtures, "args"), "")

    output, status = run_step(BUILD, "ARGS" => File.join(@fixtures, "args"))

    assert_predicate status, :success?, output
    assert_equal "build --output #{File.join(@temp, 'site')}\n", File.read(File.join(@fixtures, "args"))
  end

  def test_installs_the_archive_that_ci_builds_for_linux_on_x86_64
    app = CI.dig("jobs", "app", "strategy", "matrix", "include").find { it["platform"] == "x86_64-linux" }

    assert_equal "ubuntu-24.04", app["runner"]
    assert_equal "rdoculous-x86_64-linux.tar.gz", ARCHIVE
  end

  private def serve_release(listed: nil)
    app = File.join(@folder, "rdoculous-x86_64-linux")
    FileUtils.mkdir_p(app)
    write_executable(File.join(app, "rdoculous"), %(#!/bin/sh\necho "$@" >>"$ARGS"\n))
    archive = File.join(@fixtures, ARCHIVE)
    system("tar", "-czf", archive, "-C", @folder, "rdoculous-x86_64-linux", exception: true)
    File.write(File.join(@fixtures, "SHA256SUMS"), "#{'2' * 64}  #{OTHER_ARCHIVE}\n#{listed || Digest::SHA256.file(archive).hexdigest}  #{ARCHIVE}\n")
  end

  private def run_install = run_step(INSTALL)

  private def run_step(step, extra = {}) = Open3.capture2e(environment.merge(extra), "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", step.fetch("run"))

  private def environment = {
    "WORKFLOW_REPOSITORY" => "setdef/RDoculous",
    "VERSION" => "0.2.0",
    "RUNNER_TEMP" => @temp,
    "FIXTURES" => @fixtures,
    "PATH" => "#{File.join(@folder, 'bin')}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}",
  }

  private def write_executable(path, text)
    File.write(path, text)
    File.chmod(0o755, path)
  end
end
