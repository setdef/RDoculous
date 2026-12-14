# frozen_string_literal: true

require_relative "test_helper"

class SettingTest < Minitest::Test
  def test_has_a_property_it_is_given_whatever_its_value = assert_equal [true, true, false], %w[path mode title].map { setting(%(section path="docs/**" mode=1\n)).property?(it) }

  private def setting(text) = RDoculous::Setting.new(Ferro::Kdl::KdlDocument.parse(text).nodes.fetch(0))
end
