# frozen_string_literal: true

require_relative "test_helper"

class ExamplesTest < Minitest::Test
  def test_takes_the_ruby_and_markdown_files_in_examples_as_examples = assert_equal %w[examples/cart.rb examples/checkout/README.md], %w[examples/cart.rb examples/checkout/README.md README.md lib/examples/cart.rb examples/logo.png].select { RDoculous::Glob.match?(RDoculous::Examples::PATTERN, it) }

  def test_takes_the_ruby_files_in_examples_as_the_examples_sources = assert_equal %w[examples/cart.rb examples/checkout/app.rb], %w[examples/cart.rb examples/checkout/app.rb examples/checkout/README.md lib/examples/cart.rb examples.rb].select { RDoculous::Examples.source?(it) }

  def test_takes_the_signatures_in_sig_examples_as_the_examples_signatures = assert_equal %w[sig/examples/cart/app.rbs sig/examples/app.rbs], %w[sig/examples/cart/app.rbs sig/examples/app.rbs sig/examples.rbs sig/shop/examples/cart.rbs examples/cart/app.rb sig/examples/cart/app.rb].select { RDoculous::Examples.signature?(it) }
end
