# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/shop"

class VersionsTest < Minitest::Test
  def test_has_trunk_then_the_highest_release_of_each_minor_version_highest_first = assert_equal %w[trunk v1.3.0-rc.1 v1.2.1 v1.1.0], versions.to_a.map(&:label)

  def test_s_latest_is_its_highest_release_that_isn_t_a_prerelease
    versions = self.versions

    assert_equal "v1.2.1", versions.latest.label
    assert_same versions.to_a[2], versions.latest
  end

  def test_s_latest_is_trunk_without_a_release_that_isn_t_a_prerelease = versions.with(releases: RDoculous::Releases.new([RDoculous::Release::Tag.new("v1.0.0.rc1")], latest_folder: RDoculous::LatestFolder::FOLDER, series: RDoculous::Series.new(RDoculous::MinorVersion)) { |tag, _| tag }).then { assert_same it.trunk, it.latest }

  def test_places_its_versions_in_the_root_setting_s_folders = assert_equal [RDoculous::SiteFolder::ROOT, RDoculous::LatestFolder::FOLDER], [versions(RDoculous::Root::TrunkDocs.new).trunk.folder, versions(RDoculous::Root::TrunkDocs.new).latest_folder]

  def test_builds_each_version_s_docs_from_the_files_the_sources_select = assert_equal [RDoculous::Sources::DEFAULT] * 4, versions.to_a.map(&:sources)

  private def versions(root = RDoculous::Root::FrontPage.new) = RDoculous::Versions.of(checkout: RDoculous::GitCheckout.new(root: Shop.repository.root), sources: RDoculous::Sources::DEFAULT, root:)
end
