# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require_relative "../test_helper"
require_relative "../support/nested_lists"

class UnparseableFilesTest < Minitest::Test
  Version = Data.define(:files) do
    def folder = RDoculous::SiteFolder.new(["v0.9"])
    def label = "v0.9.1"
    def main_page = RDoculous::MainPage::DEFAULT
    def read(paths) = files.slice(*paths)
    def copies(paths) = read(paths)
    def hosting = RDoculous::NoHosting::NONE
    def surroundings = RDoculous::Surroundings::NONE
    def rdoc_options = RDoculous::RDocOptions.new("")
    def documented = files
    def publishable = RDoculous::PublishableFiles.new(listed: files.keys, sources: RDoculous::Sources::DEFAULT)
    def supplies = RDoculous::Supplies::NONE
    def summary = nil
    def released? = true
  end

  BROKEN_SIGNATURE = "class Event\n  def name: (\nend\n"

  def setup
    @site = Dir.mktmpdir("rdoculous-unparseable-files-test-")
    @err = StringIO.new
  end

  def teardown = FileUtils.rm_rf(@site)

  def test_builds_the_rest_of_the_version_around_a_file_rdoc_can_t_parse
    build("README.md" => "# Shop\n", "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n", "sig/event.rbs" => BROKEN_SIGNATURE)

    assert_path_exists File.join(@site, "v0.9", "Shop.html")
    assert_includes File.read(File.join(@site, "v0.9", "index.html")), "<h1 id=\"user-content-shop\">"
  end

  def test_leaves_rdoc_s_own_report_of_the_failure_unprinted = assert_silent { build("sig/event.rbs" => BROKEN_SIGNATURE) }

  def test_says_which_version_and_file_it_left_out_and_why
    build("sig/event.rbs" => BROKEN_SIGNATURE)

    assert_match(%r{\Ardoculous: v0\.9\.1: leaving out sig/event\.rbs, which RDoc can't parse: .*Syntax error}, @err.string)
    assert_equal 1, @err.string.lines.size
  end

  def test_gives_rbs_s_line_and_reason_without_the_name_rbs_gave_its_buffer
    build("sig/event.rbs" => BROKEN_SIGNATURE)

    refute_includes @err.string, "a.rbs"
    assert_match(%r{leaving out sig/event\.rbs, which RDoc can't parse: 3:0\.\.\.3:3: Syntax error}, @err.string)
  end

  # rdoc stops with "stack level too deep".
  def test_leaves_out_a_page_whose_lists_nest_deeper_than_rdoc_can_follow
    build("README.md" => "# Shop\n", "teas.txt" => NestedLists.of(2500))

    assert_equal "rdoculous: v0.9.1: leaving out teas.txt, which RDoc can't parse: stack level too deep\n", @err.string
    assert_equal %w[README_md.html index.html], Dir.glob("*.html", base: File.join(@site, "v0.9")).sort
  end

  def test_keeps_the_classes_of_the_files_it_can_parse
    build("sig/shop.rbs" => "# The shop.\nclass Shop\nend\n", "sig/event.rbs" => BROKEN_SIGNATURE)

    assert_path_exists File.join(@site, "v0.9", "Shop.html")
    assert_empty(@err.string.lines.grep_v(%r{sig/event\.rbs}))
  end

  def test_says_nothing_of_a_version_whose_files_all_parse
    build("README.md" => "# Shop\n", "sig/event.rbs" => "class Event\nend\n")

    assert_empty @err.string
  end

  def test_names_the_file_by_its_path_in_the_version_not_in_the_folder_rdoc_read
    build("sig/event.rbs" => BROKEN_SIGNATURE)

    refute_includes @err.string, Dir.tmpdir
  end

  def test_stops_the_build_at_an_include_outside_the_version
    File.write(File.join(@site, "secret.txt"), "A secret.\n")
    # RDoc reads the version's files from a temporary folder beside this one.
    outside = "../../#{File.basename(@site)}/secret.txt"
    error = assert_raises(RDoculous::Error) { capture_io { build("lib/shop.rb" => "# :include: #{outside}\nmodule Shop\nend\n") } }

    assert_includes error.message, "which is outside the version's files"
  end

  def test_chooses_no_parser_for_a_binary_file_as_rdoc_does
    image = File.join(@site, "logo.png")
    File.binwrite(image, "\0\0")

    assert_nil RDoc::Parser.for(RDoc::TopLevel.new(image), "", RDoc::Options.new, nil)
    refute_respond_to nil, :scan
  end

  private def build(files)
    version = Version.new(files)
    switcher = RDoculous::Switcher.new(versions: [version], latest: version, current: version)
    RDoculous::Reference.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:), version:, console: RDoculous::Console.new(out: StringIO.new, err: @err)).write(@site)
  end
end
