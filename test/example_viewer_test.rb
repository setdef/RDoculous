# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class ExampleViewerTest < Minitest::Test
  def test_gives_a_ruby_example_a_listing = assert Parts.viewer.listing?("examples/cart/app.rb")

  def test_leaves_a_markdown_example_to_rdoc = assert_equal false, Parts.viewer.listing?("examples/cart/README.md")

  def test_lists_every_example_in_one_pages_section = assert_equal ["Pages"], Parts.viewer.sections.folders([RDoculous::Page.new(path: "cart/app_rb.html", title: "app.rb", file: "cart/app.rb")]).map(&:anchor_text)
end
