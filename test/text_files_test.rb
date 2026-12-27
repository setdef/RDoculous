# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class TextFilesTest < Minitest::Test
  Parsed = Data.define(:path, :http_url, :full_name, :page_name, :comment) do
    def text? = true

    def parse(comment) = RDoc::Markdown.parse(comment)
  end

  FILES = [
    Parsed.new(path: "index.html", http_url: "README_md.html", full_name: "README.md", page_name: "README", comment: "# Shop\n"),
    Parsed.new(path: "docs/guide_md.html", http_url: "docs/guide_md.html", full_name: "docs/guide.md", page_name: "guide", comment: "# The guide\n"),
    Parsed.new(path: "examples/cart/app_rb.html", http_url: "examples/cart/app_rb.html", full_name: "examples/cart/app.rb", page_name: "app", comment: "# `app.rb`\n"),
    Parsed.new(path: "test/cart_test_rb.html", http_url: "test/cart_test_rb.html", full_name: "test/cart_test.rb", page_name: "cart_test", comment: "# `cart_test.rb`\n"),
  ].freeze

  SIDEBAR = RDoculous::Sidebar.new(hidden: [], sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: "Tests", pattern: RDoculous::PathPattern.new(text: "test/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY))]))

  def test_names_a_section_s_source_file_by_its_name_and_any_other_page_by_its_title = assert_equal(
    [["Tests", ["Cart Test"]], ["Pages", ["Shop", "The guide", "<code>app.rb</code>"]]],
    folders(SIDEBAR).map { |folder| [folder.anchor_text, folder.pages.map { folder.anchor_text_of(it) }] }
  )

  def test_lists_the_main_page_at_its_file_s_page = assert_equal "README_md.html", folders(SIDEBAR).last.pages.first.path

  def test_leaves_a_hidden_page_out_of_its_folder = assert_equal %w[README.md examples/cart/app.rb], folders(SIDEBAR.with(hidden: [RDoculous::PathPattern.new(text: "docs")])).last.pages.map(&:file)

  def test_indexes_the_main_page_at_its_file_s_page_with_the_other_pages = assert_includes RDoculous::TextFiles.of(FILES, SIDEBAR).pages.pages.map(&:path), "README_md.html"

  private def folders(sidebar) = RDoculous::TextFiles.of(FILES, sidebar).folders
end
