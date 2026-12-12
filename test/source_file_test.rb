# frozen_string_literal: true

require_relative "test_helper"

class SourceFileTest < Minitest::Test
  def test_names_the_classes_a_file_may_define_nearest_first = assert_equal %w[shop/cart shop], names("lib/shop/cart.rb")

  def test_reads_an_rbs_file_in_sig_the_same_way = assert_equal %w[shop/cart shop], names("sig/shop/cart.rbs")

  def test_leaves_a_folder_named_lib_or_sig_below_the_first_level_in_the_names = assert_equal %w[shop/sublib/cart shop/sublib shop], names("lib/shop/sublib/cart.rb")

  def test_leaves_a_dot_in_a_folder_name_that_looks_like_an_extension = assert_equal %w[shop.rb_utils/cart shop.rb_utils], names("lib/shop.rb_utils/cart.rb")

  private def names(path) = RDoculous::SourceFile.new(path:).names
end
