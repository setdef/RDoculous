# frozen_string_literal: true

require_relative "test_helper"

class UnplacedTest < Minitest::Test
  def test_sits_in_no_folder = assert_equal [], RDoculous::Unplaced.folders

  def test_leads_a_link_to_a_source_file_to_the_run_s_own_class_pages = assert_nil RDoculous::Unplaced.class_pages

  def test_renders_no_examples = assert_same false, RDoculous::Unplaced.examples?

  def test_places_a_run_that_nothing_placed_at_the_root_of_the_version = assert_equal ["cart/app.rb", nil, false], RDoc::Options.new.then { [it.in_version("cart/app.rb"), it.class_pages, it.examples?] }
end
