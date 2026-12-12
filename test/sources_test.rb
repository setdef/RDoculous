# frozen_string_literal: true

require_relative "test_helper"

class SourcesTest < Minitest::Test
  DOCUMENTED = %w[README README.md README.rdoc CHANGELOG.md AGENTS.md doc/index.md doc/guides/start.md docs/setup.rdoc lib/shop.rb lib/shop/cart/item.rb sig/shop.rbs sig/shop/cart.rbs sig/examples.rbs sig/shop/examples/cart.rbs examples/cart.rb examples/checkout/app.rb examples/checkout/README.md].freeze

  LEFT_OUT = %w[CHANGELOG.txt lib/README.md test/fixtures/notes.md doc/logo.png docs/notes.txt lib/shop.rbs sig/examples/cart/app.rbs sig/examples/app.rbs sig/shop.rb test/shop_test.rb examples/logo.png examples/checkout/Gemfile examples/checkout/app.rbs Gemfile shop.gemspec].freeze

  def test_builds_from_the_readme_the_root_s_markdown_the_pages_the_code_the_signatures_and_the_examples = assert_equal DOCUMENTED, DOCUMENTED.select { RDoculous::Sources.include?(it) }

  def test_leaves_out_every_other_file = assert_empty LEFT_OUT.select { RDoculous::Sources.include?(it) }

  def test_takes_the_markdown_and_rdoc_files_in_doc_and_docs_as_guides = assert_equal %w[doc/guides/start.md docs/setup.rdoc], %w[doc/guides/start.md docs/setup.rdoc doc/logo.png README.md lib/doc/guide.md examples/doc/guide.md CHANGELOG.md].select { RDoculous::Sources.guide?(it) }

  def test_takes_the_markdown_readme_as_the_main_page = assert_equal "README.md", RDoculous::Sources.main_page(%w[lib/shop.rb README.rdoc README.md])

  def test_takes_another_readme_as_the_main_page_when_there_is_no_markdown_one = assert_equal "README.rdoc", RDoculous::Sources.main_page(%w[README.rdoc README])

  def test_has_no_main_page_without_a_readme = assert_nil RDoculous::Sources.main_page(%w[lib/shop.rb doc/README.md])
end
