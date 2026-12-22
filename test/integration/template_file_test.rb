# frozen_string_literal: true

require_relative "../test_helper"

class TemplateFileTest < Minitest::Test
  def test_reads_a_template_of_rdoculous_by_its_path_from_lib = assert_equal File.expand_path("../../lib/rdoculous/index.html.erb", __dir__), RDoculous::Template.read("index.html.erb").filename
end
