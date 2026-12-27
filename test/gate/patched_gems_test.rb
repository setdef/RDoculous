# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"
require "rubygems/package"
require "tmpdir"
require_relative "../test_helper"
require_relative "../../tasks/notices/notices"

# RDoculous changes commonmarker and selma
# (docs/contributors/building-the-app.md, "RDoculous's changes to commonmarker
# and selma").
class PatchedGemsTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  # The files that the script reads, from the project's top.
  SOURCES = %w[Gemfile.lock build/patches tasks/git_local_variables.rb tasks/patched_gems].freeze

  CHANGED = %w[commonmarker selma].freeze

  def setup = @folder = Dir.mktmpdir("rdoculous-patched-gems-test-")

  def teardown = FileUtils.rm_rf(@folder)

  # magnus 0.9.4 from crates.io, its newest release, reads lengths of 32 bits.
  # So a release of a gem that takes it has to get RDoculous's change too.
  def test_no_gem_written_in_rust_takes_magnus_from_crates_io
    taking = Notices::RustGem.app.select { |rust_gem| rust_gem.checksums.keys.any? { it.start_with?("magnus ") } }

    assert_empty taking.map(&:name)
  end

  # Bundler keeps an installed gem of the same version, so after a change of a
  # patch it could go on using the gem from before.
  def test_each_changed_gem_that_is_installed_is_the_one_that_setup_makes
    make(ROOT)

    CHANGED.each { assert_empty changed_files(installed(it)), it }
  end

  def test_a_gem_that_is_there_already_stays_and_a_damaged_one_is_made_again
    make(ROOT)
    commonmarker, selma = CHANGED.map { File.join(made, "#{installed(it).full_name}.gem") }
    File.utime(Time.at(0), Time.at(0), commonmarker)
    File.write(selma, "cut short")

    output = make(ROOT)

    assert_equal Time.at(0), File.mtime(commonmarker)
    assert_includes output, "#{File.basename(selma)} has the SHA-256 "
    refute_includes output, File.basename(commonmarker)
  end

  def test_a_changed_patch_without_a_new_number_stops
    root = copy_of_the_sources
    patch = Dir.glob(File.join(root, "build/patches/commonmarker-*.patch")).first
    File.write(patch, "--- /dev/null\n+++ b/vendor/magnus/CHANGED\n@@ -0,0 +1 @@\n+changed\n", mode: "a")

    output, status = run_script(root)

    refute_predicate status, :success?
    assert_includes output, "Gemfile.lock has another SHA-256 for #{File.basename(patch, '.patch')}"
  end

  private def made = File.join(@folder, "made")

  private def run_script(root) = Open3.capture2e(Gem.ruby, File.join(root, "tasks/patched_gems/patched_gems.rb"), made)

  private def make(root)
    output, status = run_script(root)

    assert_predicate status, :success?, output
    output
  end

  private def installed(name) = Bundler.load.specs.find { it.name == name }

  # The files of the made gem that the installed one lacks, or has with other
  # bytes.
  private def changed_files(spec)
    package = Gem::Package.new(File.join(made, "#{spec.full_name}.gem"))
    extracted = File.join(@folder, spec.name)
    package.extract_files(extracted)

    package.spec.files.reject do |file|
      installed_file = File.join(spec.full_gem_path, file)
      File.file?(installed_file) && FileUtils.identical?(installed_file, File.join(extracted, file))
    end
  end

  private def copy_of_the_sources
    root = File.join(@folder, "root")
    SOURCES.each do |path|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      FileUtils.cp_r(File.join(ROOT, path), File.join(root, path))
    end
    root
  end
end
