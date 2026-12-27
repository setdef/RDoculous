# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ReleaseTagsTest < Minitest::Test
  def test_takes_a_tag_of_v_and_a_version_as_a_release_by_default = assert_equal %w[v0.1 v01.2.3 v1 v2.0.0 v2.1.0-rc.1 v2.4.0.pre v3.a], names(%w[v0.1 v01.2.3 v1 v2.0.0 v2.1.0-rc.1 v2.4.0.pre v3.a], RDoculous::ReleaseTags::DEFAULT)

  def test_takes_no_other_tag_by_default = assert_empty names(%w[2.3.0 nightly release-v2.6.0 v vwatchme_1 V1.0.0 v1.0.0+build url/v1.0.0], RDoculous::ReleaseTags::DEFAULT)

  def test_takes_the_version_from_what_follows_the_text_before_the_star = assert_equal [["ferro-url/v0.17.1", "0.17.1"]], of("ferro-url/v*").among(%w[ferro-url/v0.17.1 ferro-url-pattern/v0.1.0 v1.0.0 ferro-url/v]).map { [it.name, it.number] }

  def test_reads_the_text_before_the_star_as_it_is_written = assert_equal ["a.{b,c}]/1.0"], names(["a.{b,c}]/1.0", "a.b]/1.0", "axb]/1.0"], of("a.{b,c}]/*"))

  def test_takes_a_tag_with_the_text_of_any_of_several = assert_equal %w[usage_lib/v0.2.0 usage-lib/v0.1.0], names(%w[usage_lib/v0.2.0 usage-lib/v0.1.0 usage/v0.3.0], of("usage_lib/v*", "usage-lib/v*"))

  def test_gives_a_tag_the_version_that_the_first_text_to_read_one_gives = assert_equal [["rel-1.2.3", "1.2.3"]], of("x*", "rel-*", "rel-1.*").among(%w[rel-1.2.3]).map { [it.name, it.number] }

  private def of(*texts) = RDoculous::ReleaseTags.of(texts)

  private def names(names, release_tags) = release_tags.among(names).map(&:name)
end
