# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class CountsTest < Minitest::Test
  RELEASED = { "README.rdoc" => "= Shop\n", "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n" }.freeze

  TRUNK = { "lib/cart.rb" => "class Cart\n  MAX = 2\n\n  # Adds an item.\n  def add(item) = item\n\n  attr_reader :items\nend\n" }.freeze

  def setup = @repository = Repository.new.write(RELEASED).commit(tag: "v1.0.0").write(TRUNK).commit

  def teardown = @repository.delete

  def test_prints_what_rdoc_counts_in_trunk_as_rdoc_does = assert_equal timeless(rdoc_s_counts), timeless(build)

  def test_prints_them_once_when_it_writes_trunk_s_docs_twice
    settings("root \"trunk\"\nversions \"trunk\"\ncanonical-root \"https://example.com/\"\n")

    assert_equal timeless(rdoc_s_counts), timeless(build)
  end

  def test_prints_none_for_a_site_without_trunk
    settings("versions \"latest\"\n")

    assert_empty build
  end

  def test_ends_a_build_with_them
    log = StringIO.new
    run_build(out: log, err: log)

    assert_match(/^rdoculous: building trunk\n.*^rdoculous: wrote the site to .*\n\nFiles: .*\nElapsed: .*\n\z/m, log.string)
  end

  def test_prints_none_when_the_build_fails
    @repository.write("README.rdoc" => "= Shop\n\n{Gone}[gone.html]\n").commit

    assert_empty(StringIO.new.tap { |out| assert_equal 1, RDoculous::CommandLine.new(out:, err: StringIO.new, folder: @repository.root).run(["build"]) }.string)
  end

  private def settings(text) = @repository.write(RDoculous::SettingsFile::PATH => text)

  private def build = StringIO.new.tap { run_build(out: it, err: StringIO.new) }.string

  private def run_build(out:, err:) = assert_equal(0, RDoculous::CommandLine.new(out:, err:, folder: @repository.root).run(["build"]))

  private def rdoc_s_counts
    printed, = capture_io { RDoc::RDoc.new.document(["--root", @repository.root, "--output", File.join(@repository.root, "tmp/rdoc"), *[*RELEASED, *TRUNK].map { |path, _| File.join(@repository.root, path) }]) }
    printed[/^\nFiles:.*/m]
  end

  private def timeless(counts) = counts.sub(/^Elapsed: .*/, "")
end
