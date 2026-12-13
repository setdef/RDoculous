# frozen_string_literal: true

# The Ruby of a class whose page has every kind of id the class page of
# RDoc's Aliki theme gives: a class, sections, constants, attributes, and
# methods of each visibility.
module CartSource
  RUBY = <<~RUBY
    module Shop
      # The cart.
      class Cart
        MAX = 10

        # The items.
        attr_reader :items

        # Adds an item.
        def add(item) = item

        def self.empty = new

        private def secret = 1

        # :section: Pricing

        # The price of an item.
        def price = 1
      end
    end
  RUBY
end
