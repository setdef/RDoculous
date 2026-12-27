# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class FolderPathTest < Minitest::Test
  # With the drive on Windows.
  SHOP = RDoculous::FolderPath.new(File.expand_path("/shop"))

  def test_holds_a_file_at_any_depth = assert SHOP.holds?("/shop/lib/../doc/usage.txt")

  def test_holds_no_file_above_it = refute SHOP.holds?("/shop/doc/../../secret.txt")

  def test_holds_no_file_in_a_folder_whose_name_starts_with_its_own = refute SHOP.holds?("/shop-keys/secret.txt")

  def test_gives_a_file_that_it_holds_back = assert_equal "/shop/usage.txt", SHOP.confine("/shop/usage.txt") { flunk "Refused the file" }

  def test_refuses_a_file_outside_it_with_the_message_given = assert_equal "secret.txt is private", assert_raises(RDoculous::Error) { SHOP.confine("/secret.txt") { "secret.txt is private" } }.message

  def test_finds_what_is_at_a_path_from_it = assert_equal File.expand_path("/shop/doc"), SHOP.inside("./lib/../doc/")

  def test_finds_nothing_at_its_own_path_or_outside_it = [".", "..", "../doc", "/doc"].each { assert_nil SHOP.inside(it), it }

  def test_gives_the_path_in_it_of_a_file_that_it_holds = assert_equal "doc/usage.txt", SHOP.relative("/shop/lib/../doc/usage.txt")

  def test_leaves_the_path_of_a_file_outside_it_full = assert_equal File.expand_path("/secret.txt"), SHOP.relative("/shop/../secret.txt")
end
