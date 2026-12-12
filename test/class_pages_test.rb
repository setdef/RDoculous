# frozen_string_literal: true

require_relative "test_helper"

class ClassPagesTest < Minitest::Test
  def test_keys_a_class_name_and_the_path_that_matches_it_as_one_string_in_lowercase_without_underscores
    assert_equal "shop/htmlreceipt", RDoculous::ClassPages.key("Shop::HTMLReceipt")
    assert_equal "shop/htmlreceipt", RDoculous::ClassPages.key("shop/html_receipt")
  end

  def test_keys_each_level_of_a_nested_name = assert_equal "a/b/c", RDoculous::ClassPages.key("A::B::C")
end
