# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/written_settings"

class ChosenFilesTest < Minitest::Test
  README = RDoculous::MainPage::DEFAULT

  FILES = %w[README.md AGENTS.md LICENSE docs/drafts/new.md docs/setup.rdoc examples/README.md lib/shop.rb test/README.md].freeze

  def test_builds_from_the_files_that_rdoc_chooses = assert_equal %w[README.md LICENSE lib/shop.rb], chosen(documented: %w[lib/shop.rb LICENSE README.md]).among(FILES)

  def test_leaves_out_a_file_a_pattern_of_the_settings_covers = assert_equal %w[README.md LICENSE docs/setup.rdoc], chosen(documented: FILES, excluded: %w[AGENTS.md docs/drafts examples lib test]).among(FILES)

  def test_leaves_out_the_main_page_when_a_pattern_covers_it = assert_empty chosen(main_page: RDoculous::MainPage.new(names: ["AGENTS.md"]), excluded: ["AGENTS.md"]).among(%w[AGENTS.md])

  def test_builds_from_the_main_page_that_the_settings_give = assert_equal %w[lib/shop.rb AGENTS.md], chosen(main_page: RDoculous::MainPage.new(names: ["AGENTS.md"]), documented: %w[lib/shop.rb]).among(FILES)

  # A .document file can list no README, and rdoc then opens the docs with an
  # empty page.
  def test_builds_from_the_readme_when_rdoc_doesn_t_choose_one = assert_equal %w[lib/shop.rb README.md], chosen(documented: %w[lib/shop.rb]).among(FILES)

  def test_builds_from_no_other_readme_when_rdoc_chooses_one = assert_equal %w[README.rdoc], chosen(documented: %w[README.rdoc]).among(%w[README.md README.rdoc])

  def test_leaves_out_the_readme_that_rdoc_doesn_t_choose_when_a_pattern_covers_it = assert_equal %w[lib/shop.rb], chosen(documented: %w[lib/shop.rb], excluded: ["README.md"]).among(FILES)

  def test_builds_from_nothing_that_the_version_lacks = assert_empty chosen(documented: %w[lib/gone.rb]).among(%w[LICENSE])

  def test_builds_from_the_files_a_section_lists_by_their_types = assert_equal %w[demos/widgets/barchart.rb demos/app_todo/app.js], chosen(sections: LISTING).among(%w[demos/widgets/barchart.rb demos/app_todo/app.js demos/app_todo/app.ts test/cart_test.rb])

  def test_leaves_out_a_file_a_section_lists_when_a_pattern_covers_it = assert_empty chosen(excluded: ["demos/drafts"], sections: LISTING).among(%w[demos/drafts/chart.rb])

  def test_builds_from_every_markdown_or_rdoc_file_a_section_covers_wherever_it_is = assert_equal %w[proofs/README.md proofs/induction/lemma-1.md proofs/induction/lemma-2.rdoc .github/NOTES.md], chosen(sections: sections("proofs/**", ".github/**")).among(%w[proofs/README.md proofs/induction/lemma-1.md proofs/induction/lemma-2.rdoc proofs/notes.txt .github/NOTES.md .github/ci.yml test/README.md])

  def test_builds_from_every_markdown_or_rdoc_file_a_group_covers_in_a_section_without_a_path = assert_equal %w[proofs/README.md proofs/induction/lemma-1.rdoc], chosen(sections: GROUPED).among(%w[proofs/README.md proofs/induction/lemma-1.rdoc proofs/notes.txt test/README.md])

  def test_builds_from_a_file_that_can_be_private_only_when_a_section_s_pattern_names_it = assert_equal %w[.github/NOTES.md docs/guide.md], chosen(sections: sections(".github/**", "docs"), doubtful: RDoculous::HiddenFiles).among(%w[.github/NOTES.md .github/a/.new.md docs/guide.md docs/.draft.md])

  def test_builds_from_a_file_that_can_be_private_when_rdoc_or_the_main_page_s_setting_chooses_it = assert_equal %w[docs/.draft.md .github/README.md], chosen(main_page: RDoculous::MainPage.new(names: [".github/README.md"]), documented: %w[docs/.draft.md], doubtful: RDoculous::HiddenFiles).among(%w[.github/README.md .github/NOTES.md docs/.draft.md])

  GROUPED = WrittenSettings.of(%(section "Learn More" {\n  group "Proofs" path="proofs/**"\n}\n)).sidebar.sections

  LISTING = RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.of("rb,js")))])

  private def sections(*patterns) = RDoculous::Sections.new(all: patterns.map { RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: it)) })

  private def chosen(main_page: README, documented: Set[], doubtful: Set[], excluded: [], **)
    sources = RDoculous::Sources.new(main_page:, excluded: excluded.map { RDoculous::PathPattern.new(text: it) }, **)
    RDoculous::ChosenFiles.new(sources:, main_page:, documented:, doubtful:)
  end
end
