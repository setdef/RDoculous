# frozen_string_literal: true

require_relative "test_helper"

class SourcesTest < Minitest::Test
  DOCUMENTED = %w[README README.md README.rdoc CHANGELOG.md AGENTS.md doc/index.md doc/guides/start.md docs/setup.rdoc lib/shop.rb lib/shop/cart/item.rb sig/shop.rbs sig/shop/cart.rbs sig/examples.rbs sig/shop/examples/cart.rbs examples/cart.rb examples/checkout/app.rb examples/checkout/README.md].freeze

  LEFT_OUT = %w[CHANGELOG.txt lib/README.md test/fixtures/notes.md doc/logo.png docs/notes.txt lib/shop.rbs sig/examples/cart/app.rbs sig/examples/app.rbs sig/shop.rb test/shop_test.rb examples/logo.png examples/checkout/Gemfile examples/checkout/app.rbs Gemfile shop.gemspec].freeze

  def test_builds_from_the_readme_the_root_s_markdown_the_pages_the_code_the_signatures_and_the_examples = assert_equal DOCUMENTED, DOCUMENTED.select { RDoculous::Sources::DEFAULT.include?(it) }

  def test_leaves_out_every_other_file = assert_empty LEFT_OUT.select { RDoculous::Sources::DEFAULT.include?(it) }

  def test_leaves_out_a_file_a_pattern_of_the_settings_covers = assert_equal %w[README.md docs/setup.rdoc], %w[README.md AGENTS.md docs/setup.rdoc docs/drafts/new.md].select { EXCLUDING.include?(it) }

  def test_leaves_out_the_main_page_when_a_pattern_covers_it = refute RDoculous::Sources.new(main_page: RDoculous::MainPage.new(named: "AGENTS.md"), excluded: [RDoculous::PathPattern.new(text: "AGENTS.md")]).include?("AGENTS.md")

  def test_excludes_a_file_of_any_kind_that_a_pattern_covers = assert_equal [true, false], %w[docs/drafts/chart.png doc/chart.png].map { EXCLUDING.excludes?(it) }

  def test_excludes_nothing_by_default = refute RDoculous::Sources::DEFAULT.excludes?("AGENTS.md")

  EXCLUDING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: %w[AGENTS.md docs/drafts].map { RDoculous::PathPattern.new(text: it) })

  def test_builds_from_the_files_a_section_lists_by_their_types = assert_equal %w[demos/widgets/barchart.rb demos/app_todo/app.js], %w[demos/widgets/barchart.rb demos/app_todo/app.js demos/app_todo/app.ts test/cart_test.rb].select { LISTING.include?(it) }

  def test_leaves_out_a_file_a_section_lists_when_a_pattern_covers_it = refute RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: [RDoculous::PathPattern.new(text: "demos/drafts")], sections: LISTING.sections).include?("demos/drafts/chart.rb")

  LISTING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_types: RDoculous::FileTypes.of("rb,js"))]))

  def test_takes_the_markdown_and_rdoc_files_in_doc_and_docs_as_guides = assert_equal %w[doc/guides/start.md docs/setup.rdoc], %w[doc/guides/start.md docs/setup.rdoc doc/logo.png README.md lib/doc/guide.md examples/doc/guide.md CHANGELOG.md].select { RDoculous::Sources.guide?(it) }
end
