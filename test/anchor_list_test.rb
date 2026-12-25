# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class AnchorListTest < Minitest::Test
  def test_lists_the_headings_and_then_the_ids = assert_equal %w[h1 h2 a b], RDoculous::AnchorList.new(headings: %w[h1 h2], ids: %w[a b]).to_a

  def test_lists_nothing_when_the_group_is_empty = assert_empty RDoculous::AnchorList.new(headings: %w[h1], ids: []).to_a
end
