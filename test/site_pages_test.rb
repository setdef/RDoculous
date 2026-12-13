# frozen_string_literal: true

require_relative "test_helper"

class SitePagesTest < Minitest::Test
  PAGES = RDoculous::SitePages.new(site: RDoculous::Standalone.new(folders: %w[docs], title: "Guides"))

  FILES = { "docs/README.md" => "# The guides\n", "docs/how-to/release.md" => "Steps.\n", "docs/reference/cli.rdoc" => "= CLI\n", "docs/notes.md.txt" => "# Notes\n" }.freeze

  def test_has_a_page_only_for_a_file_whose_name_ends_in_md = refute_includes PAGES.all(FILES).map(&:file), "docs/notes.md.txt"

  def test_has_a_page_for_each_markdown_file = assert_equal %w[docs/README_md.html docs/how-to/release_md.html], PAGES.all(FILES).map(&:path)

  def test_titles_a_page_by_its_first_heading = assert_equal "The guides", PAGES.all(FILES).fetch(0).title

  def test_titles_a_page_without_a_heading_by_its_name = assert_equal "release", PAGES.all(FILES).fetch(1).title

  def test_keeps_each_page_s_path_in_the_version_so_the_sections_hold_it = assert_equal %w[docs/README.md docs/how-to/release.md], PAGES.all(FILES).map(&:file)
end
