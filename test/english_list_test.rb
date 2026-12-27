# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class EnglishListTest < Minitest::Test
  def test_has_commas_from_the_third_item_on = assert_equal(["a", "a and b", "a, b, and c"], [%w[a], %w[a b], %w[a b c]].map { RDoculous::EnglishList.new(items: it).to_s })
end
