# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class ClassPageAnchorsTest < Minitest::Test
  def test_lists_the_ids_of_each_class_page_by_its_path
    store = RDoc::Store.new(RDoc::Options.new)
    shop = store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop")
    shop.add_class(RDoc::NormalClass, "Hidden").document_self = false

    assert_equal({ "Shop.html" => RDoculous::ClassAnchors.new(shop).to_a }, RDoculous::ClassPageAnchors.new(store).to_h)
  end
end
