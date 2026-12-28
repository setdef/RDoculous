# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/parts"

class DocsTest < Minitest::Test
  DOCS = Parts.docs

  def test_is_labeled_as_its_version_is = assert_equal "v1.0", DOCS.label

  def test_gives_no_file_a_listing_without_file_types_in_its_sections = assert_equal false, DOCS.listing?("demos/cart.rb")

  def test_gives_a_ruby_example_no_listing_without_its_type_in_its_section = assert_equal false, DOCS.listing?("examples/cart/app.rb")

  def test_gives_a_ruby_example_a_listing_with_its_type_in_its_section = assert Parts.examples.listing?("examples/cart/app.rb")

  FILES = { "README.md" => "", "docs/tea.md" => "", "lib/shop.rb" => "", "logo.png" => "" }.freeze

  def test_reads_the_files_that_rdoc_chooses_and_the_version_has_with_the_readme = assert_equal %w[README.md docs/tea.md lib/shop.rb], chosen(%w[lib/shop.rb docs/tea.md ../secret.rb]).first

  def test_opens_a_run_with_the_readme = assert_equal "README.md", chosen(%w[lib/shop.rb]).last.main_page

  def test_opens_a_run_with_the_main_page_in_its_options = assert_equal "docs/tea.md", chosen(%w[docs/tea.md], { "main_page" => "docs/tea.md" }).last.main_page

  def test_opens_a_run_with_the_main_page_in_the_settings_whatever_its_options_give = assert_equal "docs/tea.md", chosen(%w[docs/tea.md lib/shop.rb], { "main_page" => "lib/shop.rb" }, names: ["docs/tea.md"]).last.main_page

  def test_has_the_code_of_the_files_that_rdoc_chooses_alone_in_the_reference = assert_equal [true, false], chosen(%w[lib/shop.rb]).last.part.then { |part| %w[lib/shop.rb README.md].map { part.reference?(it) } }

  def test_has_no_code_in_the_reference_before_rdoc_chooses = refute RDoculous::Docs.new(version: Parts.version(FILES)).reference?("lib/shop.rb")

  def test_leaves_a_markdown_example_to_rdoc = assert_equal false, DOCS.listing?("examples/cart/README.md")

  # What RDoc is to read when it has chosen +files+, and the options of the run.
  private def chosen(files, options = {}, names: [])
    options = RDoc::Options.new(options)
    [RDoculous::Docs.new(version: Parts.version(FILES, sources: RDoculous::Sources.new(main_page: RDoculous::MainPage.new(names:)))).choose(files, options), options]
  end
end
