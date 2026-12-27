# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class IncludePathTest < Minitest::Test
  PATH = RDoculous::IncludePath.new(%w[/shop/doc /shop], root: "/shop")

  def test_is_the_list_of_its_folders = assert_equal %w[/shop/lib /shop/doc /shop], ["/shop/lib"].concat(PATH)

  def test_holds_a_file_under_its_root = assert PATH.holds?("/shop/lib/../doc/usage.txt")

  def test_holds_no_file_above_its_root = refute PATH.holds?("/shop/doc/../../secret.txt")

  def test_holds_no_file_in_a_folder_whose_name_starts_with_its_root_s = refute PATH.holds?("/shop-keys/secret.txt")

  def test_gives_the_path_of_a_file_from_its_root = assert_equal %w[doc/usage.txt ../secret.txt], ["/shop/lib/../doc/usage.txt", "/secret.txt"].map { PATH.relative(it) }
end
