# frozen_string_literal: true

require_relative "test_helper"

class SourcesTest < Minitest::Test
  DOCUMENTED = %w[README README.md README.rdoc CHANGELOG.md AGENTS.md doc/index.md doc/guides/start.md docs/setup.rdoc lib/shop.rb lib/shop/cart/item.rb sig/shop.rbs sig/shop/cart.rbs sig/examples.rbs sig/shop/examples/cart.rbs examples/cart.rb examples/checkout/app.rb examples/checkout/README.md].freeze

  LEFT_OUT = %w[CHANGELOG.txt lib/README.md test/fixtures/notes.md doc/logo.png docs/notes.txt lib/shop.rbs sig/examples/cart/app.rbs sig/examples/app.rbs sig/shop.rb test/shop_test.rb examples/logo.png examples/checkout/Gemfile examples/checkout/app.rbs Gemfile shop.gemspec].freeze

  def test_builds_from_the_readme_the_root_s_markdown_the_pages_the_code_the_signatures_and_the_examples = assert_equal DOCUMENTED, DOCUMENTED.select { RDoculous::Sources.include?(it) }

  def test_leaves_out_every_other_file = assert_empty LEFT_OUT.select { RDoculous::Sources.include?(it) }

  def test_takes_the_ruby_and_markdown_files_in_examples_as_examples = assert_equal %w[examples/cart.rb examples/checkout/README.md], %w[examples/cart.rb examples/checkout/README.md README.md lib/examples/cart.rb examples/logo.png].select { RDoculous::Sources.example?(it) }

  def test_takes_only_the_ruby_files_in_examples_as_ruby_examples = assert_equal %w[examples/checkout/app.rb], %w[examples/checkout/app.rb examples/checkout/README.md lib/shop.rb lib/examples/cart.rb].select { RDoculous::Sources.ruby_example?(it) }

  def test_takes_the_signatures_in_sig_examples_as_the_examples_signatures = assert_equal %w[sig/examples/cart/app.rbs sig/examples/app.rbs], %w[sig/examples/cart/app.rbs sig/examples/app.rbs sig/examples.rbs sig/shop/examples/cart.rbs examples/cart/app.rb sig/examples/cart/app.rb].select { RDoculous::Sources.example_signature?(it) }

  def test_takes_the_markdown_readme_as_the_main_page = assert_equal "README.md", RDoculous::Sources.main_page(%w[lib/shop.rb README.rdoc README.md])

  def test_takes_another_readme_as_the_main_page_when_there_is_no_markdown_one = assert_equal "README.rdoc", RDoculous::Sources.main_page(%w[README.rdoc README])

  def test_has_no_main_page_without_a_readme = assert_nil RDoculous::Sources.main_page(%w[lib/shop.rb doc/README.md])
end
