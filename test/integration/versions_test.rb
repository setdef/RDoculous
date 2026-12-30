# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/shop"

class VersionsTest < Minitest::Test
  Tags = Data.define(:names, :holding_folder)

  Prerelease = Data.define(:prerelease?, :any_docs?)

  def test_has_trunk_then_the_highest_release_of_each_minor_version_highest_first = assert_equal %w[trunk v1.3.0-rc.1 v1.2.1 v1.1.0], versions.to_a.map(&:label)

  def test_s_latest_is_its_highest_release_that_isn_t_a_prerelease
    versions = self.versions

    assert_equal "v1.2.1", versions.latest.label
    assert_same versions.to_a[2], versions.latest
  end

  def test_s_latest_is_trunk_without_a_release_that_isn_t_a_prerelease = versions.with(releases: RDoculous::Releases.new(Tags.new(%w[v1.0.0.rc1], %w[v1.0.0.rc1]), places: RDoculous::ReleasePlaces.new(latest_folder: RDoculous::LatestFolder::FOLDER, selection: RDoculous::Selection.new(series: RDoculous::Series.new(RDoculous::MinorVersion), tags: RDoculous::ReleaseTags::DEFAULT, oldest: RDoculous::NoOldestVersion::NONE))) { |tag, _| Prerelease.new(tag.prerelease?, true) }).then { assert_same it.trunk, it.latest }

  def test_places_its_versions_in_the_root_setting_s_folders = assert_equal [RDoculous::SiteFolder::ROOT, RDoculous::LatestFolder::FOLDER], [versions(RDoculous::Root::TrunkDocs.new).trunk.folder, versions(RDoculous::Root::TrunkDocs.new).latest_folder]

  def test_builds_each_version_s_docs_from_the_files_the_sources_select = assert_equal [RDoculous::Sources::DEFAULT] * 4, versions.to_a.map(&:sources)

  def test_leaves_out_the_releases_below_the_oldest_version_setting = assert_equal %w[trunk v1.3.0-rc.1 v1.2.1], versions(oldest: RDoculous::OldestVersion.of("1.2.0")).to_a.map(&:label)

  def test_builds_trunk_whatever_the_oldest_version_setting_is = assert_equal %w[trunk], versions(oldest: RDoculous::OldestVersion.of("9.0.0")).to_a.map(&:label)

  def test_s_latest_is_trunk_when_the_oldest_version_setting_leaves_out_every_release_that_isn_t_a_prerelease = versions(oldest: RDoculous::OldestVersion.of("1.3.0")).then { assert_same it.trunk, it.latest }

  def test_has_the_highest_release_of_each_series_that_its_lineup_chooses = assert_equal [%w[trunk trunk], %w[v1.3.0-rc.1 v1], %w[v1.2.1 latest]], versions(lineup: "major").to_a.map { [it.label, it.folder.path] }

  private def versions(root = RDoculous::Root::FrontPage.new, oldest: RDoculous::NoOldestVersion::NONE, lineup: "minor") = RDoculous::Versions.of(checkout: RDoculous::GitCheckout.new(root: Shop.repository.root), sources: RDoculous::Sources::DEFAULT, settings: RDoculous::Settings::DEFAULT.with(root:, releases: RDoculous::Settings::DEFAULT.releases.with(lineup: RDoculous::Lineup::NAMED.fetch(lineup), oldest_version: oldest)))
end
