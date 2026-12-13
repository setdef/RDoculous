# frozen_string_literal: true

require_relative "test_helper"

class TemplateTest < Minitest::Test
  def test_reads_a_template_of_rdoculous_by_its_path_from_lib = assert_equal File.expand_path("../lib/rdoculous/index.html.erb", __dir__), RDoculous::Template.read("index.html.erb").filename

  def test_leaves_out_a_line_of_ruby_that_starts_with_a_dash = assert_equal "<ul>\n<li>Cart</li>\n</ul>\n", render("<ul>\n<%- if name -%>\n<li><%= name %></li>\n<%- end -%>\n</ul>\n")

  def test_reads_the_template_s_bytes_as_utf_8 = assert_equal "Café Cart\n", render("Caf\xC3\xA9 <%= name %>\n".b)

  def test_names_the_template_s_file_in_a_backtrace = assert_equal "docs/list.html.erb", RDoculous::Template.of("docs/list.html.erb", "").filename

  private def render(text) = RDoculous::Template.of("docs/list.html.erb", text).result_with_hash(name: "Cart")
end
