# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class HeadingReferenceTest < Minitest::Test
  HEADINGS = %w[Shop@Set+up README@no+such+heading README@Usage Shop@Production docs/guide.md@usage+Notes Shop#pay@Errors RDoc::Markup@Links README@What%27s+new Shop@2024+Changes Shop@1.0.0+Released README@7-Zip+support README@HEAD+Section README@Beef README@Defaced README@Ruby4].freeze

  # Each can be a branch, a word, a version, a commit, or a date.
  OTHERS = %w[Shop@main Shop@my-branch README@usage README@no-such-heading README@setup---usage Shop@HEAD Shop@HEAD~1 Shop@v7 Shop@7 Shop@V7 Shop@7-beta Shop@v7-RC1 Shop@2.0.0.RC1 Shop@1.0.0+build.5 Shop@2026-12-27 Shop@2026-12-27T10:00:00Z Shop@2026-12-27T10:00+01:00 Shop@708656c7 Shop@708656C7 Shop@708656c7-Dirty Shop@ABCDEF1 CHANGELOG@abc1234].freeze

  def test_means_a_link_when_what_follows_the_at_reads_as_a_heading = assert_empty HEADINGS.select { lookalike(it) }

  def test_only_looks_like_a_link_with_a_lowercase_label_head_a_version_a_commit_or_a_date_after_the_at = assert_empty OTHERS.reject { lookalike(it) }

  def test_reads_as_its_author_wrote_it = assert_equal "Shop@v7", lookalike("Shop@v7")

  def test_has_a_heading_with_an_at_after_a_name = assert_equal [true, true, false, false, false], ["Shop@x", "Shop#pay@x", "Shop", "#-@", "String#+@"].map { RDoculous::HeadingReference.new(text: it).labeled? }

  private def lookalike(text) = RDoculous::HeadingReference.new(text:).lookalike
end
