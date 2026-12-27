# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class MainPageTest < Minitest::Test
  def test_takes_the_markdown_readme_as_the_main_page = assert_equal %w[--main README.md], RDoculous::MainPage::DEFAULT.arguments(%w[lib/shop.rb README.rdoc README.md])

  def test_takes_another_readme_as_the_main_page_when_there_is_no_markdown_one = assert_equal %w[--main README.rdoc], RDoculous::MainPage::DEFAULT.arguments(%w[README.rdoc README])

  def test_has_no_main_page_without_a_readme = assert_empty RDoculous::MainPage::DEFAULT.arguments(%w[lib/shop.rb doc/README.md])

  def test_takes_the_named_file_as_the_main_page_in_place_of_the_readme = assert_equal %w[--main profile/README.md], page.arguments(%w[README.md profile/README.md])

  def test_takes_the_readme_as_the_main_page_when_no_file_has_the_name = assert_equal %w[--main README.md], page.arguments(%w[README.md])

  def test_takes_the_named_file_as_the_main_page_without_a_readme = assert_equal %w[--main profile/README.md], page.arguments(%w[lib/shop.rb profile/README.md])

  def test_opens_docs_with_the_named_file_wherever_it_is = assert_equal "profile/README.md", page.opener(%w[README.md], from: %w[README.md profile/README.md])

  def test_opens_docs_with_the_readme_that_they_are_built_from_before_another = assert_equal "README.rdoc", RDoculous::MainPage::DEFAULT.opener(%w[README.rdoc], from: %w[README.md README.rdoc])

  def test_opens_docs_that_aren_t_built_from_a_readme_with_the_one_there_is = assert_equal "README.md", RDoculous::MainPage::DEFAULT.opener(%w[lib/shop.rb], from: %w[README.md lib/shop.rb])

  def test_opens_no_docs_without_a_readme = assert_nil page.opener(%w[lib/shop.rb])

  def test_takes_another_file_where_the_named_one_is_missing = assert_equal [%w[--main profile/README.md], %w[--main TEA.md]], [%w[profile/README.md TEA.md README.md], %w[TEA.md README.md]].map { page.or("TEA.md").arguments(it) }

  def test_stays_the_same_without_another_file = assert_equal page, page.or(nil)

  private def page = RDoculous::MainPage.new(names: ["profile/README.md"])
end
