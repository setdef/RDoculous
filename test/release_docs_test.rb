# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ReleaseDocsTest < Minitest::Test
  # A tag's files by name alone, so that reading one fails the test.
  Named = Data.define(:listed) do
    def doubtful = RDoculous::NoFile

    def read(_paths) = raise("read a file")
  end

  def test_knows_from_its_readme_alone_that_it_has_docs = assert_predicate release(%w[README.md lib/shop.rb]), :any_docs?

  def test_knows_from_the_main_page_in_the_settings_that_it_has_docs = assert_predicate release(%w[docs/guide.rdoc lib/shop.rb], main_page: "docs/guide.rdoc"), :any_docs?

  def test_parses_a_release_whose_readme_the_settings_exclude = assert_raises(RuntimeError) { release(%w[README.md lib/shop.rb], excluded: [RDoculous::PathPattern.new(text: "README.md")]).any_docs? }

  private def release(listed, main_page: nil, excluded: []) = RDoculous::Release.new(revision: Named.new(listed), tag: RDoculous::Release::Tag.new("v1.0.0", "1.0.0"), folder: RDoculous::SiteFolder.new(["v1.0"]), sources: RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT.or(main_page), excluded:))
end
