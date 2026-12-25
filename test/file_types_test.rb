# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class FileTypesTest < Minitest::Test
  RUBY_AND_JAVASCRIPT = RDoculous::FileTypes.new(extensions: %w[.rb .js])

  def test_includes_a_file_of_one_of_its_types_by_its_extension = assert_equal [true, true], %w[demos/widgets/barchart.rb demos/app_todo/app.js].map { RUBY_AND_JAVASCRIPT.include?(it) }

  def test_leaves_out_a_file_of_another_type = assert_equal false, RUBY_AND_JAVASCRIPT.include?("demos/app_todo/app.ts")

  def test_leaves_out_a_file_whose_name_only_ends_as_a_type_does = assert_equal [false, false], %w[demos/rb demos/app.rbs].map { RUBY_AND_JAVASCRIPT.include?(it) }

  def test_leaves_out_a_markdown_or_rdoc_file_whatever_its_types = assert_equal [false, false, true], %w[docs/guide.md docs/setup.rdoc test/cart_test.rb].map { RDoculous::FileTypes.of("md,rdoc,rb").include?(it) }

  def test_tells_types_apart_by_case = assert_equal false, RUBY_AND_JAVASCRIPT.include?("demos/APP.JS")

  def test_reads_the_extensions_of_a_setting_separated_by_commas = assert_equal RUBY_AND_JAVASCRIPT, RDoculous::FileTypes.of("rb,js")

  def test_reads_an_extension_without_the_spaces_around_it = assert_equal RUBY_AND_JAVASCRIPT, RDoculous::FileTypes.of(" rb , js ")

  def test_reads_no_type_from_an_empty_place_between_commas = assert_equal RUBY_AND_JAVASCRIPT, RDoculous::FileTypes.of("rb,,js,")

  def test_reads_no_type_from_no_setting = assert_equal RDoculous::FileTypes::NONE, RDoculous::FileTypes.of(nil)

  def test_has_no_types_by_default = assert_empty RDoculous::FileTypes::NONE.extensions

  def test_s_ruby_includes_a_ruby_file_alone = assert_equal [true, false], %w[cart/app.rb cart/README.md].map { RDoculous::FileTypes::RUBY.include?(it) }
end
