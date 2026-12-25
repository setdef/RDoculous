# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/repository"

class TagsOfARepositoryTest < Minitest::Test
  def test_lists_each_tag_of_v_and_a_version_rubygems_reads = assert_equal %w[v0.1 v01.2.3 v1 v1.2.3.4 v2.0.0], names(%w[v2.0.0 v1.2.3.4 v1 v0.1 v01.2.3]).sort

  def test_leaves_out_tags_that_name_no_release = assert_empty names(%w[2.3.0 nightly release-v2.6.0 v vwatchme_1 V1.0.0 v1.0.0+build])

  def test_lists_prereleases = assert_equal %w[v2.1.0-rc.1 v2.4.0.pre v3.a], names(%w[v2.1.0-rc.1 v2.4.0.pre v3.a]).sort

  private def names(tags)
    repository = Repository.new.commit
    tags.each { repository.git("tag", it) }
    RDoculous::Release::Tag.all(RDoculous::Git.new(repository.root)).map(&:name)
  ensure
    repository&.delete
  end
end
