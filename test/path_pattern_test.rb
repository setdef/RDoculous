# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class PathPatternTest < Minitest::Test
  def test_covers_a_file_whose_path_it_matches = assert covers?("AGENTS.md", "AGENTS.md")

  def test_covers_every_file_below_a_folder_it_names = assert covers?("docs/contributors", "docs/contributors/tools/rake.md")

  def test_covers_every_file_at_any_depth_below_a_folder_with_two_stars = assert_equal [true, true], %w[docs/drafts/a.md docs/drafts/old/b.md].map { covers?("docs/drafts/**", it) }

  def test_never_crosses_a_slash_with_one_star = refute covers?("*.md", "doc/guide.md")

  def test_covers_a_file_at_the_root_with_two_stars_and_a_slash = assert covers?("**/README.md", "README.md")

  def test_covers_either_of_the_names_in_braces = assert_equal [true, true, false], %w[docs/how-to/a.md docs/reference/b.md docs/tutorials/c.md].map { covers?("docs/{how-to,reference}/**", it) }

  def test_covers_no_file_beside_a_folder_it_names = refute covers?("docs/contributors", "docs/contributors.md")

  def test_covers_no_folder_above_the_one_it_names = refute covers?("docs/contributors/**", "docs/guide.md")

  def test_s_base_is_the_names_before_its_first_wildcard = assert_equal [%w[docs contributors], %w[docs], %w[demos app_], %w[docs contributors]], %w[docs/contributors/** docs/{how-to,reference}/** demos/app_* docs/contributors].map { RDoculous::PathPattern.new(text: it).base }

  def test_s_base_is_its_whole_text_when_it_starts_with_a_wildcard = assert_equal %w[** README.md], RDoculous::PathPattern.new(text: "**/README.md").base

  def test_names_the_whole_folders_before_its_first_wildcard = assert_equal [%w[docs contributors], %w[docs], %w[demos], %w[docs], []], %w[docs/contributors/** docs/{how-to,reference}/** demos/app_* docs/contributors **/README.md].map { RDoculous::PathPattern.new(text: it).folders }

  def test_names_no_folder_after_a_wildcard_it_starts_with = assert_empty RDoculous::PathPattern.new(text: "*/docs/**").folders

  private def covers?(pattern, path) = RDoculous::PathPattern.new(text: pattern).covers?(path)
end
