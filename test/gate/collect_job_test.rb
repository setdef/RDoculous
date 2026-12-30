# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"
require "rubygems/package"
require "tmpdir"
require "yaml"
require_relative "../test_helper"

# The job that gives Cutter the files of a release, which can't know which apps
# it should have (docs/contributors/releasing.md).
class CollectJobTest < Minitest::Test
  JOBS = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__)).fetch("jobs")
  DOWNLOAD, CHECK, REFUSE, UPLOAD = JOBS.fetch("collect").fetch("steps")

  # The archive of each row of the app job, and of the mac-app job.
  APPS = JOBS.dig("app", "strategy", "matrix", "include").map do
    "rdoculous-#{it['platform']}.#{it['runner'].start_with?('windows') ? 'zip' : 'tar.gz'}"
  end
  APPS << File.basename(JOBS.dig("mac-app", "steps").last.dig("with", "path"))

  def setup = @folder = Dir.mktmpdir("rdoculous-collect-test-")

  def teardown = FileUtils.rm_rf(@folder)

  def test_passes_when_the_run_has_the_app_of_every_system_that_ci_builds_one_for
    output, status = check(APPS)

    assert_predicate status, :success?, output
  end

  def test_stops_and_says_which_apps_are_missing_and_what_to_do
    present = APPS.first
    output, status = check([present])

    refute_predicate status, :success?
    assert_includes output, "::error title=Apps missing from the release::"
    APPS.drop(1).each { assert_includes output, it }
    refute_includes output, present
    assert_includes output, "Run the job that builds each one again"
  end

  def test_names_every_app_when_the_run_has_none
    output, status = check([])

    refute_predicate status, :success?
    APPS.each { assert_includes output, it }
  end

  APPS.each do |missing|
    define_method(:"test_stops_when_#{missing.tr('.-', '__')}_is_missing") do
      output, status = check(APPS - [missing])

      refute_predicate status, :success?, output
      assert_includes output, missing
    end
  end

  # The names don't tell them apart: Fledge's gem for systems without an app has
  # this name too.
  def test_refuses_the_gem_of_the_gemspec
    dependencies = Gem::Specification.load(File.expand_path("../../rdoculous.gemspec", __dir__)).runtime_dependencies
    output, status = refuse { build_gem(it, dependencies) }

    refute_predicate status, :success?
    assert_includes output, "::error title=An ordinary gem in the release::Fledge didn't write apps/rdoculous-0.1.0.gem,"
  end

  def test_takes_a_gem_that_depends_on_nothing
    output, status = refuse { build_gem(it, []) }

    assert_equal ["", true], [output, status.success?]
  end

  def test_takes_a_release_without_gems
    output, status = refuse { FileUtils.touch(File.join(it, APPS.first)) }

    assert_equal ["", true], [output, status.success?]
  end

  # A gem that nothing can read could be any gem.
  def test_stops_at_a_gem_that_it_can_t_read = refute_predicate(refuse { File.write(File.join(it, "rdoculous-0.1.0.gem"), "no gem") }.last, :success?)

  # The release has what this job uploads, so it checks the files before.
  def test_uploads_for_the_release_the_folder_that_it_checked
    assert_equal ["app-*", true, "apps"], DOWNLOAD["with"].values_at("pattern", "merge-multiple", "path")
    assert_equal %w[release apps], UPLOAD["with"].values_at("name", "path")
    assert_equal "release", JOBS.dig("release", "with", "artifact")
  end

  # When an attempt before has collected the apps, its release artifact is there.
  def test_replaces_the_release_artifact_of_an_earlier_attempt = assert UPLOAD.dig("with", "overwrite")

  # When one app job runs again, the other apps come from the artifacts of the
  # attempt before, and the rerun one replaces its artifact. GitHub lets anyone rerun
  # a job for 30 days after the run began.
  def test_keeps_each_app_for_a_later_attempt
    refute(JOBS.values.flat_map { it.fetch("steps", []) }.any? { it.dig("with", "delete-merged") })
    assert_equal [[true, 30], [true, 30]], %w[app mac-app].map { JOBS.dig(it, "steps").last["with"].values_at("overwrite", "retention-days") }
  end

  private def check(archives)
    apps = File.join(@folder, "apps")
    FileUtils.rm_rf(apps)
    # When the run has no app at all, download-artifact doesn't make the folder.
    archives.each { FileUtils.touch(File.join(FileUtils.mkdir_p(apps).first, it)) }
    bash(CHECK)
  end

  private def refuse
    yield FileUtils.mkdir_p(File.join(@folder, "apps")).first
    bash(REFUSE)
  end

  private def build_gem(folder, dependencies)
    spec = Gem::Specification.new("rdoculous", "0.1.0") do |gem|
      gem.summary = "Builds docs"
      gem.authors = ["setdef"]
      dependencies.each { gem.add_dependency(it.name, it.requirement) }
    end
    Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { Gem::Package.build(spec, true, false, File.join(folder, spec.file_name)) }
  end

  # GitHub Actions runs bash with these flags.
  private def bash(step) = Open3.capture2e(step.fetch("env", {}), "bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", step.fetch("run"), chdir: @folder)
end
