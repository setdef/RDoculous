# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ReleasesTest < Minitest::Test
  def test_has_the_newest_release_of_each_minor_version_newest_first = assert_equal %w[v10.1.0 v1.10.0 v1.9.10 v0.1.0], names(%w[v0.1.0 v1.9.2 v1.10.0 v10.1.0 v1.9.10 v1.9.3])

  def test_puts_each_release_s_docs_in_its_minor_version_s_folder = assert_equal({ "v1.9.10" => "v1.9" }, folders(%w[v1.9.10]))

  def test_has_the_release_of_the_highest_version_of_each_minor_version = assert_equal %w[v1.2.3.4 v1.1], names(%w[v1.1 v1.2.3.4 v1.2.3])

  def test_has_of_two_equal_versions_the_one_whose_tag_sorts_last = assert_equal %w[v1.2.3 v1.0.0], names(%w[v1.0.0 v1.0 v1.2.3 v01.2.3])

  def test_has_one_release_of_a_version_that_two_forms_of_tag_give
    release_tags = RDoculous::ReleaseTags.of(%w[usage-lib/v* usage_lib/v*])
    given = %w[usage_lib/v0.5.0 usage-lib/v0.5.0]

    assert_equal [["usage_lib/v0.5.0"]] * 2, [given, given.reverse].map { releases(it, release_tags:).to_a.map(&:name) }
  end

  def test_orders_a_release_above_its_prereleases = assert_equal %w[v1.0.0], names(%w[v1.0.0.rc1 v1.0.0 v1.0.0.pre v1.0.0-beta.1])

  def test_orders_prereleases_as_rubygems_does = assert_equal [%w[v1.0.0.rc1], %w[v1.0.0.pre]], [names(%w[v1.0.0.pre v1.0.0.rc1 v1.0.0-beta.1]), names(%w[v1.0.0-beta.1 v1.0.0.pre])]

  def test_has_the_highest_prerelease_of_a_minor_version_without_a_release = assert_equal({ "v1.1.0.rc2" => "v1.1", "v1.0.0" => "v1.0" }, folders(%w[v1.0.0 v1.1.0.rc1 v1.1.0.rc2]))

  def test_puts_the_latest_release_in_the_latest_folder_when_a_prerelease_has_its_minor_version_s = assert_equal({ "v1.5.1.rc1" => "v1.5", "v1.5.0" => "latest", "v1.4.2" => "v1.4" }, folders(%w[v1.4.2 v1.5.0 v1.5.1.rc1]))

  def test_puts_the_latest_release_in_its_minor_version_s_folder_beside_a_higher_prerelease_of_another = assert_equal({ "v2.0.0.rc1" => "v2.0", "v1.5.0" => "v1.5" }, folders(%w[v1.5.0 v2.0.0.rc1]))

  def test_puts_no_release_in_the_latest_folder_without_a_release_that_isn_t_a_prerelease = assert_equal({ "v1.0.0.rc1" => "v1.0" }, folders(%w[v1.0.0.rc1]))

  def test_s_latest_is_the_release_of_the_highest_version_that_isn_t_a_prerelease_in_its_folder = assert_equal Placed.new("v1.5.0", "latest"), releases(%w[v1.4.2 v1.5.0 v1.5.1.rc1]).latest

  def test_has_no_latest_without_a_release_that_isn_t_a_prerelease = assert_nil releases(%w[v1.0.0.rc1]).latest

  def test_leaves_out_the_releases_below_the_oldest_version = assert_equal %w[v1.2.0 v1.1.0], names(%w[v0.9.0 v1.0.0 v1.1.0 v1.2.0], oldest: oldest("1.1.0"))

  def test_leaves_out_the_prereleases_of_the_oldest_version = assert_equal %w[v1.0.0], names(%w[v0.9.0 v1.0.0.rc1 v1.0.0-beta.1 v1.0.0], oldest: oldest("1.0.0"))

  def test_has_a_release_of_a_version_equal_to_the_oldest_version = assert_equal %w[v1.0], names(%w[v1.0], oldest: oldest("1.0.0"))

  def test_has_a_prerelease_above_the_oldest_version = assert_equal %w[v1.1.0.rc1], names(%w[v1.0.0 v1.1.0.rc1], oldest: oldest("1.0.1"))

  def test_puts_the_highest_release_above_the_oldest_version_in_the_latest_folder_beside_a_higher_prerelease = assert_equal({ "v1.5.1.rc1" => "v1.5", "v1.5.0" => "latest", "v1.4.2" => "v1.4" }, folders(%w[v1.3.0 v1.4.2 v1.5.0 v1.5.1.rc1], oldest: oldest("1.4.0")))

  def test_has_no_latest_when_every_release_that_isn_t_a_prerelease_is_below_the_oldest_version = assert_nil releases(%w[v0.9.0 v1.0.0.rc1], oldest: oldest("1.0.0")).latest

  def test_has_no_release_when_the_oldest_version_is_above_every_one = assert_empty names(%w[v0.9.0 v1.0.0], oldest: oldest("2.0.0"))

  def test_has_the_highest_release_of_each_major_version_in_its_folder = assert_equal({ "v2.0.0.rc1" => "v2", "v1.5.0" => "v1", "v0.9.0" => "v0" }, folders(%w[v0.1.0 v0.9.0 v1.0.0 v1.5.0 v2.0.0.rc1], level: RDoculous::MajorVersion))

  def test_puts_the_latest_release_in_the_latest_folder_when_a_prerelease_has_its_major_version_s = assert_equal({ "v1.6.0.rc1" => "v1", "v1.5.0" => "latest" }, folders(%w[v1.5.0 v1.6.0.rc1], level: RDoculous::MajorVersion))

  def test_has_each_release_in_its_own_folder_and_a_prerelease_in_its_release_s = assert_equal({ "v1.0.1.rc1" => "v1.0.1", "v1.0.0" => "v1.0.0" }, folders(%w[v1.0.0.rc1 v1.0.0 v1.0.1.rc1], level: RDoculous::PatchVersion))

  def test_has_only_the_latest_release_in_the_latest_folder_without_series = assert_equal({ "v1.1.0" => "latest" }, folders(%w[v1.0.0 v1.1.0 v1.2.0.rc1], series: RDoculous::NoSeries::NONE))

  def test_has_no_release_without_series_or_a_release_that_isn_t_a_prerelease = assert_empty folders(%w[v1.0.0.rc1], series: RDoculous::NoSeries::NONE)

  def test_puts_the_highest_prerelease_in_the_latest_folder_without_series_a_release_or_trunk_s_docs = assert_equal({ "v1.1.0.rc1" => "latest" }, folders(%w[v1.0.0.rc1 v1.1.0.rc1], series: RDoculous::NoSeries::NONE, trunk: BARE_TRUNK))

  def test_puts_the_highest_prerelease_in_its_series_s_folder_without_a_release_or_trunk_s_docs = assert_equal({ "v1.1.0.rc1" => "v1.1", "v1.0.0.rc1" => "v1.0" }, folders(%w[v1.0.0.rc1 v1.1.0.rc1], trunk: BARE_TRUNK))

  def test_puts_the_latest_release_in_the_latest_folder_without_trunk_s_docs = assert_equal({ "v1.0.0" => "latest" }, folders(%w[v1.0.0 v1.1.0.rc1], series: RDoculous::NoSeries::NONE, trunk: BARE_TRUNK))

  def test_puts_a_prerelease_in_the_latest_folder_when_no_release_or_trunk_has_docs = assert_equal [["v1.1.0.rc1"], ["v1.0.0, whose commit has nothing to document"]], releases(%w[v1.0.0 v1.1.0.rc1], documented: %w[v1.1.0.rc1], series: RDoculous::NoSeries::NONE, trunk: BARE_TRUNK).then { [it.to_a.map(&:name), it.left_out] }

  def test_leaves_out_the_releases_that_don_t_hold_the_project = assert_equal [%w[v1.1.0 v1.0.1], %w[v1.2.0 v1.0.2 v0.9.1].map { "#{it}, whose commit doesn't have the project's folder" }], releases(%w[v0.9.0 v0.9.1 v1.0.0 v1.0.1 v1.0.2 v1.1.0 v1.2.0], held: %w[v1.0.0 v1.0.1 v1.1.0]).then { [it.to_a.map(&:name), it.left_out] }

  def test_s_latest_is_the_highest_that_holds_the_project = assert_equal Placed.new("v1.1.0", "latest"), releases(%w[v1.1.0 v1.1.1.rc1 v1.2.0], held: %w[v1.1.0 v1.1.1.rc1]).latest

  def test_leaves_nothing_out_when_each_release_holds_the_project = assert_empty releases(%w[v1.0.0 v1.0.1]).left_out

  def test_leaves_out_the_releases_without_docs = assert_equal [%w[v1.1.0], ["v1.2.0, whose commit has nothing to document"]], releases(%w[v1.1.0 v1.2.0], documented: %w[v1.1.0]).then { [it.to_a.map(&:name), it.left_out] }

  def test_puts_the_next_release_of_a_series_with_docs_in_the_folder_of_one_without = assert_equal({ "v1.1.0" => "v1.1", "v1.0.0" => "v1.0" }, releases(%w[v1.0.0 v1.0.1 v1.0.2 v1.1.0], documented: %w[v1.0.0 v1.1.0]).to_a.to_h { [it.name, it.folder] })

  def test_s_latest_is_the_highest_release_with_docs = assert_equal Placed.new("v1.0.0", "v1.0"), releases(%w[v1.0.0 v1.0.1 v1.1.0 v1.2.0.rc1], documented: %w[v1.0.0 v1.2.0.rc1]).latest

  def test_says_each_release_it_leaves_out_and_why = assert_equal ["v1.2.0, whose commit doesn't have the project's folder", "v1.1.0, whose commit has nothing to document", "v1.0.0, whose commit has nothing to document"], releases(%w[v1.0.0 v1.1.0 v1.2.0], held: %w[v1.0.0 v1.1.0], documented: []).left_out

  def test_makes_each_release_once
    releases = releases(%w[v1.0.0])

    assert_same releases.to_a.first, releases.latest
  end

  Tags = Data.define(:names, :holding_folder)

  Trunk = Data.define(:any_docs?)

  TRUNK = Trunk.new(true)

  BARE_TRUNK = Trunk.new(false)

  Placed = Data.define(:name, :folder, :documented) do
    def initialize(name:, folder:, documented: true) = super

    def any_docs? = documented

    def prerelease? = RDoculous::ReleaseTags::DEFAULT.among([name]).fetch(0).prerelease?
  end

  private def names(tags, oldest: RDoculous::NoOldestVersion::NONE) = releases(tags, oldest:).to_a.map(&:name)

  private def folders(tags, oldest: RDoculous::NoOldestVersion::NONE, level: RDoculous::MinorVersion, series: RDoculous::Series.new(level), trunk: TRUNK) = releases(tags, oldest:, series:, trunk:).to_a.to_h { [it.name, it.folder] }

  private def oldest(text) = RDoculous::OldestVersion.of(text)

  private def releases(tags, held: tags, documented: tags, oldest: RDoculous::NoOldestVersion::NONE, series: RDoculous::Series.new(RDoculous::MinorVersion), release_tags: RDoculous::ReleaseTags::DEFAULT, trunk: TRUNK) = RDoculous::Releases.new(Tags.new(tags, held), places: RDoculous::ReleasePlaces.new(trunk:, latest_folder: RDoculous::LatestFolder::FOLDER, selection: RDoculous::Selection.new(series:, tags: release_tags, oldest:))) { |tag, folder| Placed.new(tag.name, folder.path, documented.include?(tag.name)) }
end
