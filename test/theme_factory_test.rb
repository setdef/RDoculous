# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ThemeFactoryTest < Minitest::Test
  FOLDER = "https://example.com/docs/trunk/"

  Made = Struct.new(:store, :options, :look, :part)

  Look = Data.define do
    def address(page) = "#{FOLDER}#{page}"
  end

  def test_makes_a_theme_of_the_class_it_is_given = assert_equal [:store, Look.new, :part], made.to_h.values_at(:store, :look, :part)

  def test_gives_the_theme_options_with_the_address_of_the_first_page = assert_equal "#{FOLDER}index.html", made.options.canonical_root

  def test_leaves_the_options_of_the_store_the_address_of_the_folder
    options = RDoc::Options.new.tap { it.canonical_root = FOLDER }
    made(options)

    assert_equal FOLDER, options.canonical_root
  end

  private def made(options = RDoc::Options.new) = RDoculous::Theme::Factory.new(Made, Look.new, :part).new(:store, options)
end
