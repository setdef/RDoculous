# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "../test_helper"

class RootedOptionsTest < Minitest::Test
  def setup
    @root = RDoculous::RealFolder.of(Dir.mktmpdir("rdoculous-rooted-options-test-tmp-")).path
    FileUtils.mkdir_p(File.join(@root, "docs/how-to"))
  end

  def teardown = FileUtils.rm_rf(@root)

  def test_excludes_by_the_path_from_the_root_with_a_slash_before_it = assert_equal %w[bin/shop lib/tmp/a.rb], excluded(["^bin", "/bin/", "tmp"], %w[bin/shop lib/bins.rb lib/shop.rb lib/tmp/a.rb])

  def test_excludes_by_each_pattern_of_rdoc_s_too = assert_equal %w[shop.gemspec], excluded([], %w[shop.gemspec shop.rb])

  def test_excludes_nothing_without_a_pattern = assert_nil finished("apply_default_exclude" => false).exclude

  def test_copies_the_files_and_folders_that_there_are = assert_equal [File.join(@root, "docs")], finished("static_path" => %w[docs gone]).static_path

  def test_reads_the_folder_of_pages_and_keeps_it_in_the_names_of_the_files
    options = finished("page_dir" => "./docs")

    assert_equal [[".", File.join(@root, "docs")], nil], [options.files, options.page_dir]
    assert_equal "tea.md", options.pages_folder.short("docs/tea.md")
  end

  def test_reads_no_folder_of_pages_outside_the_root = ["..", "/", ".", nil].each do |folder|
    options = finished("page_dir" => folder)

    assert_equal ["."], options.files
    assert_same RDoculous::PagesFolder::NONE, options.pages_folder
  end

  def test_gives_a_main_page_by_its_path_or_its_name_in_the_folder_of_pages = assert_equal [%w[tea.md docs/tea.md], []], [finished("page_dir" => "docs", "main_page" => "tea.md"), finished({})].map(&:main_pages)

  private def finished(options) = Dir.chdir(@root) { RDoc::Options.new(options).parse(["."]).finish }

  private def excluded(patterns, files) = finished("exclude" => patterns).exclude.then { |pattern| files.select { pattern.match?(File.join(@root, it)) } }
end
