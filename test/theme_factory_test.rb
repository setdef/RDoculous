# frozen_string_literal: true

require_relative "test_helper"

class ThemeFactoryTest < Minitest::Test
  Made = Struct.new(:store, :options, :look, :part)

  def test_makes_a_theme_of_the_class_it_is_given
    made = RDoculous::Theme::Factory.new(Made, :look, :part).new(:store, :options)

    assert_equal Made.new(:store, :options, :look, :part), made
  end
end
