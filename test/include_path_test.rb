# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class IncludePathTest < Minitest::Test
  def test_is_the_list_of_its_folders = assert_equal %w[/shop/lib /shop/doc /shop], ["/shop/lib"].concat(RDoculous::IncludePath.new(%w[/shop/doc /shop], root: RDoculous::FolderPath.new("/shop")))
end
