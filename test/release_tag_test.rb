# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/repository"

class ReleaseTagTest < Minitest::Test
  Tag = RDoculous::Release::Tag

  def test_lists_each_tag_of_v_and_a_version_rubygems_reads = assert_equal %w[v0.1 v01.2.3 v1 v1.2.3.4 v2.0.0], names(%w[v2.0.0 v1.2.3.4 v1 v0.1 v01.2.3]).sort

  def test_leaves_out_tags_that_name_no_release = assert_empty names(%w[2.3.0 nightly release-v2.6.0 v vwatchme_1 V1.0.0 v1.0.0+build])

  def test_lists_prereleases = assert_equal %w[v2.1.0-rc.1 v2.4.0.pre v3.a], names(%w[v2.1.0-rc.1 v2.4.0.pre v3.a]).sort

  def test_names_its_folder_for_its_minor_version = assert_equal [RDoculous::SiteFolder.new(["v1.10"]), RDoculous::SiteFolder.new(["v1.2"]), RDoculous::SiteFolder.new(["v1.0"])], %w[v1.10.3 v1.2.3.4 v1].map { Tag.new(it).folder }

  def test_has_its_minor_version = assert_equal RDoculous::MinorVersion.new(1, 2), Tag.new("v1.2.3.4").minor

  def test_is_ordered_after_a_tag_of_a_lower_version = assert_equal 1, Tag.new("v1.10.0").ordering <=> Tag.new("v1.9.10.1").ordering

  def test_is_ordered_after_a_tag_of_an_equal_version_whose_name_sorts_first = assert_equal 1, Tag.new("v1.0.0").ordering <=> Tag.new("v1.0").ordering

  def test_tells_a_prerelease_as_rubygems_does = assert_equal [true, true, false], %w[v1.0.0.rc1 v1.0.0-beta.1 v1.0.0].map { Tag.new(it).prerelease? }

  def test_gives_its_version_as_semver_writes_it = assert_equal "1.10.3", Tag.new("v1.10.3").semver

  def test_gives_a_prerelease_and_build_as_semver_writes_them = assert_equal %w[1.0.0-beta.1 1.0.0-0a.x-y 1.0.0+build.01 1.0.0-rc.1+b], %w[v1.0.0-beta.1 v1.0.0-0a.x-y v1.0.0+build.01 v1.0.0-rc.1+b].map { Tag.new(it).semver }

  def test_gives_no_semver_of_a_version_semver_rejects = assert_equal [nil] * 8, %w[v01.2.3 v1.02.3 v1.2.03 v1.0.0-01 v1.0.0- v1.0.0+ v1.0.0.rc1 v1.0].map { Tag.new(it).semver }

  def test_gives_its_version_as_rubygems_writes_it = assert_equal %w[1.2.4 1.0.0.pre.beta.1 1.0.0.rc1], %w[v1.2.4 v1.0.0-beta.1 v1.0.0.rc1].map { Tag.new(it).gem_version }

  private def names(tags)
    repository = Repository.new.commit
    tags.each { repository.git("tag", it) }
    Tag.all(RDoculous::Git.new(repository.root)).map(&:name)
  ensure
    repository&.delete
  end
end
