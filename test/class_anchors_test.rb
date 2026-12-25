# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/cart_source"

class ClassAnchorsTest < Minitest::Test
  UNTITLED = <<~IDS.split.freeze
    class-shop-cart class-Shop::Cart 5Buntitled-5D untitled-constants MAX untitled-attributes attribute-i-items
    public-class-untitled-method-details public-class-untitled-methods method-c-empty empty-source
    public-instance-untitled-method-details public-instance-untitled-methods method-i-add add-source
    private-instance-untitled-method-details private-instance-untitled-methods method-i-secret secret-source
  IDS

  PRICING = %w[Pricing pricing public-instance-pricing-method-details public-instance-pricing-methods method-i-price price-source].freeze

  def test_lists_the_ids_the_class_page_gives_to_its_class_sections_constants_attributes_and_methods = assert_equal [*UNTITLED, *PRICING].sort, anchors.sort

  def test_leaves_out_the_source_of_a_method_that_has_none
    cart = store.find_class_named("Shop::Cart")
    cart.add_method(RDoc::AnyMethod.new("generated"))

    refute_includes RDoculous::ClassAnchors.new(cart).to_a, "generated-source"
    assert_includes RDoculous::ClassAnchors.new(cart).to_a, "method-i-generated"
  end

  def test_gives_the_untitled_section_no_id_but_its_legacy_one_and_its_titled_sections_both
    ids = anchors

    refute_includes ids, "untitled"
    assert_includes ids, "5Buntitled-5D"
    assert_includes ids, "pricing"
    assert_includes ids, "Pricing"
  end

  private def anchors = RDoculous::ClassAnchors.new(store.find_class_named("Shop::Cart")).to_a

  private def store
    options = RDoc::Options.new
    @store ||= RDoc::Store.new(options).tap do |store|
      RDoc::Parser::Ruby.new(store.add_file("lib/shop/cart.rb"), CartSource::RUBY, options, RDoc::Stats.new(store, 0)).scan
    end
  end
end
