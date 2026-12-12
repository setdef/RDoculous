# frozen_string_literal: true

require_relative "test_helper"

class ExamplesTest < Minitest::Test
  def test_takes_the_ruby_and_markdown_files_in_examples_as_examples = assert_equal %w[examples/cart.rb examples/checkout/README.md], %w[examples/cart.rb examples/checkout/README.md README.md lib/examples/cart.rb examples/logo.png].select { RDoculous::Examples.include?(it) }

  def test_takes_only_the_ruby_files_in_examples_as_ruby_examples = assert_equal %w[examples/checkout/app.rb], %w[examples/checkout/app.rb examples/checkout/README.md lib/shop.rb lib/examples/cart.rb].select { RDoculous::Examples.ruby?(it) }

  def test_takes_the_signatures_in_sig_examples_as_the_examples_signatures = assert_equal %w[sig/examples/cart/app.rbs sig/examples/app.rbs], %w[sig/examples/cart/app.rbs sig/examples/app.rbs sig/examples.rbs sig/shop/examples/cart.rbs examples/cart/app.rb sig/examples/cart/app.rb].select { RDoculous::Examples.signature?(it) }

  def test_keeps_the_files_that_aren_t_examples = assert_equal(
    { "README.md" => "a", "lib/examples/cart.rb" => "b" },
    RDoculous::Examples.outside("README.md" => "a", "examples/cart/app.rb" => "c", "lib/examples/cart.rb" => "b", "examples/README.md" => "d")
  )
end
