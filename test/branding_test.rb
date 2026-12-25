# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class BrandingTest < Minitest::Test
  Options = Struct.new(:title)
  Look = Struct.new(:name) do
    def brand(_title) = name
  end

  def test_gives_a_partial_the_title_the_look_gives_it = assert_equal "Shop", branding.titled { @options.title }

  def test_puts_the_title_back_after_a_partial = branding.tap { it.titled { nil } }.then { assert_equal "Shop v1.2.1", @options.title }

  def test_puts_the_title_back_when_a_partial_raises
    assert_raises(RuntimeError) { branding.titled { raise "broken" } }
    assert_equal "Shop v1.2.1", @options.title
  end

  private def branding
    @options = Options.new("Shop v1.2.1")
    RDoculous::Theme::Branding.new(options: @options, look: Look.new("Shop"))
  end
end
