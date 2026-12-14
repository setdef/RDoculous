# frozen_string_literal: true

require_relative "test_helper"

class UnplacedTest < Minitest::Test
  def test_gives_no_file_a_listing = assert_equal false, RDoculous::Unplaced.listing?("cart/app.rb")

  def test_gives_no_file_of_a_run_that_nothing_placed_a_listing = assert_equal false, RDoc::Options.new.listing?("examples/cart/app.rb")
end
