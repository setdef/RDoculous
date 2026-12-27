# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ReleaseTagTest < Minitest::Test
  Tag = RDoculous::Release::Tag

  def test_is_named_for_people_by_v_and_its_version_s_number = assert_equal "v0.17.1", Tag.new("ferro-url/v0.17.1", "0.17.1").label

  def test_has_git_and_hosts_read_its_whole_name = assert_equal %w[refs/tags/url/v1.0.0 url/v1.0.0], Tag.new("url/v1.0.0", "1.0.0").then { [it.id, it.ref] }

  def test_is_ordered_among_equal_versions_by_its_whole_name = assert_equal 1, Tag.new("usage_lib/v0.5.0", "0.5.0").ordering <=> Tag.new("usage-lib/v0.5.0", "0.5.0").ordering

  def test_is_ordered_after_a_tag_of_a_lower_version = assert_equal 1, tag("v1.10.0").ordering <=> tag("v1.9.10.1").ordering

  def test_is_ordered_after_a_tag_of_an_equal_version_whose_name_sorts_first = assert_equal 1, tag("v1.0.0").ordering <=> tag("v1.0").ordering

  def test_has_an_id_that_no_branch_has = assert_equal "refs/tags/v1.0.0", tag("v1.0.0").id

  def test_tells_a_prerelease_as_rubygems_does = assert_equal [true, true, false], %w[v1.0.0.rc1 v1.0.0-beta.1 v1.0.0].map { tag(it).prerelease? }

  def test_gives_its_version_as_semver_writes_it = assert_equal "1.10.3", tag("v1.10.3").semver

  def test_gives_a_prerelease_and_build_as_semver_writes_them = assert_equal %w[1.0.0-beta.1 1.0.0-0a.x-y 1.0.0+build.01 1.0.0-rc.1+b], %w[v1.0.0-beta.1 v1.0.0-0a.x-y v1.0.0+build.01 v1.0.0-rc.1+b].map { tag(it).semver }

  def test_gives_no_semver_of_a_version_semver_rejects = assert_equal [nil] * 8, %w[v01.2.3 v1.02.3 v1.2.03 v1.0.0-01 v1.0.0- v1.0.0+ v1.0.0.rc1 v1.0].map { tag(it).semver }

  def test_gives_its_version_as_rubygems_writes_it = assert_equal %w[1.2.4 1.0.0.pre.beta.1 1.0.0.rc1], %w[v1.2.4 v1.0.0-beta.1 v1.0.0.rc1].map { tag(it).gem_version }

  private def tag(name) = Tag.new(name, name.delete_prefix("v"))
end
