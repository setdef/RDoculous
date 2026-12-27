# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SourcesTest < Minitest::Test
  DOCUMENTED = %w[README README.md README.rdoc CHANGELOG.md AGENTS.md CONTRIBUTING.rdoc doc/index.md doc/guides/start.md docs/setup.rdoc lib/shop.rb lib/shop/cart/item.rb sig/shop.rbs sig/shop/cart.rbs sig/examples.rbs sig/shop/examples/cart.rbs sig/examples/cart/app.rbs sig/examples/app.rbs].freeze

  LEFT_OUT = %w[CHANGELOG.txt lib/README.md examples/README.md examples/checkout/README.md examples/checkout/notes.rdoc test/fixtures/notes.md doc/logo.png docs/notes.txt lib/shop.rbs sig/shop.rb test/shop_test.rb examples/cart.rb examples/checkout/app.rb examples/logo.png examples/checkout/Gemfile examples/checkout/app.rbs Gemfile shop.gemspec].freeze

  def test_builds_from_the_readme_the_root_s_pages_the_pages_in_doc_and_docs_the_code_and_the_signatures = assert_equal DOCUMENTED, DOCUMENTED.select { RDoculous::Sources::DEFAULT.include?(it) }

  def test_leaves_out_every_other_file = assert_empty LEFT_OUT.select { RDoculous::Sources::DEFAULT.include?(it) }

  def test_builds_from_the_documented_files_it_s_given_in_place_of_the_pattern = assert_equal %w[Gemfile lib/shop.rb], %w[README.md Gemfile lib/shop.rb lib/cart.rb].select { RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, documented: %w[Gemfile lib/shop.rb]).include?(it) }

  def test_leaves_out_a_file_a_pattern_of_the_settings_covers = assert_equal %w[README.md docs/setup.rdoc], %w[README.md AGENTS.md docs/setup.rdoc docs/drafts/new.md].select { EXCLUDING.include?(it) }

  def test_leaves_out_the_main_page_when_a_pattern_covers_it = refute RDoculous::Sources.new(main_page: RDoculous::MainPage.new(names: ["AGENTS.md"]), excluded: [RDoculous::PathPattern.new(text: "AGENTS.md")]).include?("AGENTS.md")

  def test_leaves_out_a_signature_a_pattern_of_the_settings_covers = refute RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: [RDoculous::PathPattern.new(text: "sig/examples/**")]).include?("sig/examples/cart/app.rbs")

  def test_takes_every_signature_in_sig_as_a_file_of_the_reference = assert_equal [true, true, false], %w[sig/shop/cart.rbs sig/examples/cart/app.rbs examples/cart/app.rbs].map { RDoculous::Sources.reference?(it) }

  def test_excludes_a_file_of_any_kind_that_a_pattern_covers = assert_equal [true, false], %w[docs/drafts/chart.png doc/chart.png].map { EXCLUDING.excludes?(it) }

  def test_excludes_nothing_by_default = refute RDoculous::Sources::DEFAULT.excludes?("AGENTS.md")

  EXCLUDING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: %w[AGENTS.md docs/drafts].map { RDoculous::PathPattern.new(text: it) })

  def test_builds_from_the_files_a_section_lists_by_their_types = assert_equal %w[demos/widgets/barchart.rb demos/app_todo/app.js], %w[demos/widgets/barchart.rb demos/app_todo/app.js demos/app_todo/app.ts test/cart_test.rb].select { LISTING.include?(it) }

  def test_leaves_out_a_file_a_section_lists_when_a_pattern_covers_it = refute RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: [RDoculous::PathPattern.new(text: "demos/drafts")], sections: LISTING.sections).include?("demos/drafts/chart.rb")

  def test_builds_from_every_markdown_or_rdoc_file_a_section_covers_wherever_it_is = assert_equal %w[proofs/README.md proofs/induction/lemma-1.md proofs/induction/lemma-2.rdoc demos/widgets/README.md], %w[proofs/README.md proofs/induction/lemma-1.md proofs/induction/lemma-2.rdoc proofs/notes.txt demos/widgets/README.md test/README.md].select { COVERING.include?(it) }

  def test_builds_from_every_markdown_or_rdoc_file_a_group_covers_in_a_section_without_a_path = assert_equal %w[proofs/README.md proofs/induction/lemma-1.rdoc], %w[proofs/README.md proofs/induction/lemma-1.rdoc proofs/notes.txt test/README.md].select { GROUPED.include?(it) }

  GROUPED = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, sections: RDoculous::Settings.of(Ferro::Kdl::KdlDocument.parse(%(section "Learn More" {\n  group "Proofs" path="proofs/**"\n}\n))).sidebar.sections)

  COVERING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, sections: RDoculous::Sections.new(all: %w[proofs/** demos/**].map { RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: it)) }))

  LISTING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.of("rb,js")))]))
end
