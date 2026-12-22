# frozen_string_literal: true

# A class whose page has every kind of id that Aliki's class page gives.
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
