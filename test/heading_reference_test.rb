# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class HeadingReferenceTest < Minitest::Test
  HEADINGS = %w[Shop@Set+up README@no-such-heading README@Usage docs/guide.md@usage+Notes Shop#pay@Errors RDoc::Markup@Links README@What%27s+new Shop@2024+Changes README@7-Zip+support README@Beef README@Defaced README@Ruby4 README@setup---usage].freeze

  # Each can be a branch, a word, a version, or a commit.
  OTHERS = %w[Shop@main README@usage Shop@v7 Shop@7 Shop@V7 Shop@7-beta Shop@v7-RC1 Shop@2026-12-27 Shop@708656c7 Shop@708656C7 Shop@708656c7-Dirty Shop@ABCDEF1 CHANGELOG@abc1234].freeze

  def test_means_a_link_when_what_follows_the_at_reads_as_a_heading = assert_empty HEADINGS.select { lookalike(it) }

  def test_only_looks_like_a_link_with_a_lowercase_word_a_version_or_a_commit_after_the_at = assert_empty OTHERS.reject { lookalike(it) }

  def test_reads_as_its_author_wrote_it = assert_equal "Shop@v7", lookalike("Shop@v7")

  def test_has_a_heading_with_an_at_after_a_name = assert_equal [true, true, false, false, false], ["Shop@x", "Shop#pay@x", "Shop", "#-@", "String#+@"].map { RDoculous::HeadingReference.new(text: it).labeled? }

  private def lookalike(text) = RDoculous::HeadingReference.new(text:).lookalike
end
