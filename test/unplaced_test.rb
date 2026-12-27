# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class UnplacedTest < Minitest::Test
  def test_gives_no_file_a_listing = assert_equal false, RDoculous::Unplaced.listing?("cart/app.rb")

  def test_keeps_no_file_out_of_the_reference = assert_equal true, RDoculous::Unplaced.reference?("cart/app.rb")

  def test_has_no_file_of_a_version = assert_empty RDoculous::Unplaced.read(%w[usage.txt])

  def test_has_no_file_that_a_site_can_have = assert_empty RDoculous::Unplaced.publishable.among(%w[chart.png])

  def test_gives_no_file_of_a_run_that_nothing_placed_a_listing = assert_equal false, RDoc::Options.new.part.listing?("examples/cart/app.rb")
end
