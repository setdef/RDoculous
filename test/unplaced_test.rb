# frozen_string_literal: true

require_relative "test_helper"

class UnplacedTest < Minitest::Test
  def test_leads_a_link_to_a_source_file_to_the_run_s_own_class_pages = assert_nil RDoculous::Unplaced.class_pages

  def test_gives_no_file_a_listing = assert_equal false, RDoculous::Unplaced.listing?("cart/app.rb")

  def test_leads_a_link_to_a_source_file_of_a_run_that_nothing_placed_to_its_own_class_pages = assert_nil RDoc::Options.new.class_pages
end
