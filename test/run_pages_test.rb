# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class RunPagesTest < Minitest::Test
  RUBY = <<~RUBY
    # The shop.
    module Shop
      # A cart.
      class Cart
      end

      # Another name of the cart.
      Basket = Cart
    end
  RUBY

  def test_has_a_page_for_each_class_but_another_name_of_one = assert_equal %w[Shop.html Shop/Cart.html], pages.classes.map(&:path).sort

  def test_puts_the_files_in_the_order_of_their_paths = assert_equal %w[README.md doc/guide.md], pages.files.map(&:full_name)

  def test_adds_the_main_page_at_its_file_s_path_then_an_index_of_each_folder = assert_equal %w[README_md.html doc/index.html], pages.added.map(&:path)

  def test_has_the_path_of_every_page = assert_equal Set["index.html", "Shop.html", "Shop/Cart.html", "README_md.html", "doc/guide_md.html", "doc/index.html"], pages.paths

  def test_has_a_first_page_without_a_main_page = assert_includes RDoculous::RunPages.new(store: RDoc::Store.new(RDoc::Options.new), sidebar: RDoculous::Sidebar::DEFAULT).paths, "index.html"

  private def pages = RDoculous::RunPages.new(store:, sidebar: RDoculous::Sidebar::DEFAULT)

  private def store
    options = RDoc::Options.new
    options.main_page = "README.md"
    RDoc::Store.new(options).tap do |store|
      %w[doc/guide.md README.md].each { store.add_file(it, parser: RDoc::Parser::Simple).comment = RDoc::Comment.new("Text.\n") }
      RDoc::Parser::Ruby.new(store.add_file("lib/shop.rb"), RUBY, options, RDoc::Stats.new(store, 0)).scan
      store.complete(:public)
    end
  end
end
