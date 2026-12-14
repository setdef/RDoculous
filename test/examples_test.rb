# frozen_string_literal: true

require_relative "test_helper"

class ExamplesTest < Minitest::Test
  def test_takes_the_signatures_in_sig_examples_as_the_examples_signatures = assert_equal %w[sig/examples/cart/app.rbs sig/examples/app.rbs], %w[sig/examples/cart/app.rbs sig/examples/app.rbs sig/examples.rbs sig/shop/examples/cart.rbs examples/cart/app.rb sig/examples/cart/app.rb].select { RDoculous::Examples.signature?(it) }
end
