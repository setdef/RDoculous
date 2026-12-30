# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SourcesTest < Minitest::Test
  def test_excludes_a_file_of_any_kind_that_a_pattern_covers = assert_equal [true, false], %w[docs/drafts/chart.png doc/chart.png].map { RDoculous::Sources::DEFAULT.with(excluded: [RDoculous::PathPattern.new(text: "docs/drafts")]).excludes?(it) }

  def test_excludes_nothing_by_default = refute RDoculous::Sources::DEFAULT.excludes?("AGENTS.md")

  def test_takes_a_markdown_or_rdoc_file_in_any_folder_for_a_page = assert_equal [true, true, true, true, false, false], %w[README.md docs/setup.rdoc .github/NOTES.md docs/menu.markdown LICENSE lib/shop.rb].map { RDoculous::Sources.page?(it) }

  def test_takes_a_markdown_file_for_a_page_whatever_the_case_of_its_extension = assert_equal [true, true], %w[test/README.MD docs/MENU.Markdown].map { RDoculous::Sources.page?(it) }

  def test_takes_a_translation_of_a_markdown_file_for_no_page = refute RDoculous::Sources.page?("README.markdown.ja")
end
