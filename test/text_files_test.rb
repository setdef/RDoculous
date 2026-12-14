# frozen_string_literal: true

require_relative "test_helper"

class TextFilesTest < Minitest::Test
  # A file as RDoc parsed it, with only what a page reads of it.
  Parsed = Data.define(:path, :full_name, :page_name, :comment) do
    def text? = true

    def parse(comment) = RDoc::Markdown.parse(comment)
  end

  FILES = [
    Parsed.new(path: "docs/guide_md.html", full_name: "docs/guide.md", page_name: "guide", comment: "# The guide\n"),
    Parsed.new(path: "examples/cart/app_rb.html", full_name: "examples/cart/app.rb", page_name: "app", comment: "# `app.rb`\n"),
    Parsed.new(path: "test/cart_test_rb.html", full_name: "test/cart_test.rb", page_name: "cart_test", comment: "# `cart_test.rb`\n"),
  ].freeze

  SIDEBAR = RDoculous::Sidebar.new(hidden: [], sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: "Tests", pattern: RDoculous::PathPattern.new(text: "test/**"), file_types: RDoculous::FileTypes::RUBY)]))

  def test_names_a_section_s_source_file_by_its_name_and_any_other_page_by_its_title =
    assert_equal ["The guide", "<code>app.rb</code>", "Cart Test"], RDoculous::TextFiles.of(FILES, SIDEBAR).shown.map { it.anchor_text(RDoculous::Calls::NONE) }
end
