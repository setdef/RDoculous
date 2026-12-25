# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class GlobTest < Minitest::Test
  def test_matches_any_folders_with_two_stars = assert RDoculous::Glob.match?("doc/**/*.md", "doc/tour/start.md")

  def test_matches_one_folder_with_a_star = refute RDoculous::Glob.match?("*.md", "doc/guide.md")

  def test_matches_either_of_the_names_in_braces = assert RDoculous::Glob.match?("{doc,docs}/*.md", "docs/guide.md")

  def test_leaves_out_a_path_that_does_not_match = refute RDoculous::Glob.match?("doc/**/*.md", "doc/guide.txt")
end
