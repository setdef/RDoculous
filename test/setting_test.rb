# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SettingTest < Minitest::Test
  def test_has_a_property_it_is_given_whatever_its_value = assert_equal [true, true, false], %w[path mode title].map { setting(%(section path="docs/**" mode=1\n)).properties.key?(it) }

  private def setting(text) = RDoculous::Setting.new(Ferro::Kdl::KdlDocument.parse(text).nodes.fetch(0))
end
