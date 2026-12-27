# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ChosenFilesTest < Minitest::Test
  DOCUMENTED = %w[README README.md README.rdoc CHANGELOG.md AGENTS.md CONTRIBUTING.rdoc doc/index.md doc/guides/start.md docs/setup.rdoc lib/shop.rb lib/shop/cart/item.rb sig/shop.rbs sig/shop/cart.rbs sig/examples.rbs sig/shop/examples/cart.rbs sig/examples/cart/app.rbs sig/examples/app.rbs].freeze

  LEFT_OUT = %w[CHANGELOG.txt lib/README.md examples/README.md examples/checkout/README.md examples/checkout/notes.rdoc test/fixtures/notes.md doc/logo.png docs/notes.txt lib/shop.rbs sig/shop.rb test/shop_test.rb examples/cart.rb examples/checkout/app.rb examples/logo.png examples/checkout/Gemfile examples/checkout/app.rbs Gemfile shop.gemspec].freeze

  def test_builds_from_the_readme_the_root_s_pages_the_pages_in_doc_and_docs_the_code_and_the_signatures = assert_equal DOCUMENTED, chosen.among(DOCUMENTED)

  def test_leaves_out_every_other_file = assert_empty chosen.among(LEFT_OUT)

  def test_builds_from_the_documented_files_it_s_given_in_place_of_the_pattern = assert_equal %w[Gemfile lib/shop.rb], chosen(documented: %w[Gemfile lib/shop.rb]).among(%w[README.md Gemfile lib/shop.rb lib/cart.rb])

  def test_leaves_out_a_file_a_pattern_of_the_settings_covers = assert_equal %w[README.md docs/setup.rdoc], chosen(EXCLUDING).among(%w[README.md AGENTS.md docs/setup.rdoc docs/drafts/new.md])

  def test_leaves_out_the_main_page_when_a_pattern_covers_it = assert_empty chosen(RDoculous::Sources.new(main_page: RDoculous::MainPage.new(names: ["AGENTS.md"]), excluded: [RDoculous::PathPattern.new(text: "AGENTS.md")])).among(["AGENTS.md"])

  def test_leaves_out_a_signature_a_pattern_of_the_settings_covers = assert_empty chosen(RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: [RDoculous::PathPattern.new(text: "sig/examples/**")])).among(["sig/examples/cart/app.rbs"])

  EXCLUDING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: %w[AGENTS.md docs/drafts].map { RDoculous::PathPattern.new(text: it) })

  def test_builds_from_the_files_a_section_lists_by_their_types = assert_equal %w[demos/widgets/barchart.rb demos/app_todo/app.js], chosen(LISTING).among(%w[demos/widgets/barchart.rb demos/app_todo/app.js demos/app_todo/app.ts test/cart_test.rb])

  def test_leaves_out_a_file_a_section_lists_when_a_pattern_covers_it = assert_empty chosen(RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, excluded: [RDoculous::PathPattern.new(text: "demos/drafts")], sections: LISTING.sections)).among(["demos/drafts/chart.rb"])

  def test_builds_from_every_markdown_or_rdoc_file_a_section_covers_wherever_it_is = assert_equal %w[proofs/README.md proofs/induction/lemma-1.md proofs/induction/lemma-2.rdoc demos/widgets/README.md], chosen(COVERING).among(%w[proofs/README.md proofs/induction/lemma-1.md proofs/induction/lemma-2.rdoc proofs/notes.txt demos/widgets/README.md test/README.md])

  def test_builds_from_every_markdown_or_rdoc_file_a_group_covers_in_a_section_without_a_path = assert_equal %w[proofs/README.md proofs/induction/lemma-1.rdoc], chosen(GROUPED).among(%w[proofs/README.md proofs/induction/lemma-1.rdoc proofs/notes.txt test/README.md])

  def test_builds_from_a_file_that_can_be_private_only_when_a_section_s_pattern_names_it = assert_equal %w[.config/shop.rb lib/shop.rb], chosen(NAMING, doubtful: RDoculous::HiddenFiles).among(%w[.config/shop.rb .config/a/.key.rb demos/.key.rb lib/shop.rb])

  def test_builds_from_a_file_that_can_be_private_when_a_document_file_or_the_main_page_s_setting_has_it = assert_equal %w[.github/README.md demos/.key.rb], chosen(NAMING.with(main_page: RDoculous::MainPage.new(names: [".github/README.md"])), documented: %w[demos/.key.rb], doubtful: RDoculous::HiddenFiles).among(%w[.github/README.md .github/NOTES.md demos/.key.rb])

  NAMING = RDoculous::Settings.of(Ferro::Kdl::KdlDocument.parse(%(section path="{.config,demos}/**" with-files="rb"\nsection path="demos" with-files="rb"\n))).sources

  GROUPED = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, sections: RDoculous::Settings.of(Ferro::Kdl::KdlDocument.parse(%(section "Learn More" {\n  group "Proofs" path="proofs/**"\n}\n))).sidebar.sections)

  COVERING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, sections: RDoculous::Sections.new(all: %w[proofs/** demos/**].map { RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: it)) }))

  LISTING = RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.of("rb,js")))]))

  private def chosen(sources = RDoculous::Sources::DEFAULT, documented: RDoculous::Sources::DOCUMENTED, doubtful: RDoculous::NoFile) = RDoculous::ChosenFiles.new(sources:, main_page: sources.main_page, documented:, doubtful:, pages_folder: RDoculous::PagesFolder::NONE)
end
