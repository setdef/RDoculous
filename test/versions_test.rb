# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/shop"

class VersionsTest < Minitest::Test
  def test_has_trunk_then_each_release_newest_first = assert_equal %w[trunk v1.2.1 v1.1.0], versions.to_a.map(&:label)

  def test_s_latest_is_its_newest_release = versions.then { assert_same it.releases.first, it.latest }

  def test_s_latest_is_trunk_without_a_release = versions.with(releases: []).then { assert_same it.trunk, it.latest }

  def test_places_its_versions_in_the_root_setting_s_folders = assert_equal [RDoculous::SiteFolder::ROOT, RDoculous::LatestFolder::FOLDER], [versions(RDoculous::Root::TrunkDocs.new).trunk.folder, versions(RDoculous::Root::TrunkDocs.new).latest_folder]

  def test_builds_each_version_s_docs_from_the_files_the_sources_select = assert_equal [RDoculous::Sources::DEFAULT] * 3, versions.to_a.map(&:sources)

  private def versions(root = RDoculous::Root::FrontPage.new) = RDoculous::Versions.of(git: RDoculous::Git.new(Shop.repository.root), sources: RDoculous::Sources::DEFAULT, root:)
end
