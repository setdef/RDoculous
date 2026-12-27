# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class IncludePathTest < Minitest::Test
  PATH = RDoculous::IncludePath.new(%w[/shop/doc /shop], root: RDoculous::StageFolder.new("/shop", RDoculous::Unplaced))

  def test_is_the_list_of_its_folders = assert_equal %w[/shop/lib /shop/doc /shop], ["/shop/lib"].concat(PATH)

  def test_looks_for_a_file_beside_the_page_first = assert_equal %w[/shop/lib/usage.txt /shop/doc/usage.txt /shop/usage.txt], PATH.places("usage.txt", "/shop/lib/shop.rb")
end
