# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/repository"

class ReleaseTagTest < Minitest::Test
  Tag = RDoculous::Release::Tag

  def test_lists_every_release_newest_first = assert_equal %w[v10.1.0 v1.10.0 v1.9.10 v1.9.3 v1.9.2 v0.1.0], names(%w[v0.1.0 v1.9.2 v1.10.0 v10.1.0 v1.9.10 v1.9.3])

  def test_leaves_out_tags_that_name_no_release = assert_equal %w[v2.0.0], names(%w[v2.0.0 v2.1.0-rc.1 v2.2 2.3.0 nightly v2.4.0.pre v2.5.0.1 release-v2.6.0])

  def test_names_its_folder_for_its_minor_version = assert_equal RDoculous::SiteFolder.new(["v1.10"]), Tag.new("v1.10.3").folder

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
