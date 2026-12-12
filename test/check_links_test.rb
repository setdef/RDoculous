# frozen_string_literal: true

require "stringio"
require_relative "test_helper"
require_relative "support/repository"

class CheckLinksTest < Minitest::Test
  BROKEN = { "README.md" => "# Shop\n\nRead [the guide](doc/gide.md) and [the install](doc/guide.md#instal).\n", "doc/guide.md" => "# Guide\n\n## Install\n" }.freeze

  def setup = @repository = Repository.new.write(BROKEN).commit

  def teardown = @repository.delete

  def test_stops_a_build_on_a_broken_link_when_the_project_opts_in
    settings("check-links #true\n")
    status, err = build

    assert_equal 1, status
    assert_equal ["rdoculous: trunk/index.html links to doc/gide_md.html, which leads nowhere", "rdoculous: trunk/index.html links to doc/guide_md.html#instal, which leads nowhere"], err.lines(chomp: true).last(2)
  end

  def test_leaves_the_output_folder_as_it_was_when_a_link_is_broken
    build
    File.write(File.join(output, "trunk", "earlier.html"), "From the build before.")
    settings("check-links #true\n")
    build

    assert_equal "From the build before.", File.read(File.join(output, "trunk", "earlier.html"))
  end

  def test_builds_a_site_with_a_broken_link_when_the_project_doesn_t_opt_in
    settings("check-links #false\n")

    assert_equal 0, build.first
    assert_path_exists File.join(output, "trunk", "index.html")
  end

  def test_builds_a_site_whose_links_all_lead_somewhere_when_the_project_opts_in
    @repository.write("README.md" => "# Shop\n\nRead [the guide](doc/guide.md) and [the install](doc/guide.md#install).\n").commit
    settings("check-links #true\n")

    assert_equal 0, build.first
  end

  def test_names_every_page_with_the_name_in_the_settings
    settings(%(name "The Shop"\n))
    build

    assert_includes File.read(File.join(output, "trunk", "index.html")), "<title>The Shop trunk</title>"
    assert_includes File.read(File.join(output, "index.html")), "<title>The Shop documentation</title>"
  end

  def test_stops_before_building_on_settings_that_don_t_match_the_schema
    settings("check-links yes\n")

    assert_equal [1, "rdoculous: .config/rdoculous/config.kdl:1: check-links takes a boolean, not yes\n"], build
    refute_path_exists output
  end

  private def settings(text) = @repository.write(RDoculous::SettingsFile::PATH => text)

  private def output = File.join(@repository.root, "tmp", "site")

  private def build
    err = StringIO.new
    status = RDoculous::CommandLine.new(out: StringIO.new, err:, folder: @repository.root).run(["build"])
    [status, err.string]
  end
end
