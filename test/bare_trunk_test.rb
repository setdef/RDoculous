# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class BareTrunkTest < Minitest::Test
  Version = Data.define(:label, :folder, :documented) do
    def initialize(label:, folder: RDoculous::SiteFolder.new([label]), documented: true) = super

    def any_docs? = documented
  end

  Releases = Data.define(:to_a, :left_out) do
    def initialize(to_a: [], left_out: []) = super

    def latest = to_a.find { !it.label.include?("rc") }
  end

  TRUNK = Version.new("trunk")

  BARE = Version.new(label: "trunk", documented: false)

  RELEASE = Version.new("v1.0.0")

  PRERELEASE = Version.new("v2.0.0.rc1")

  LINE = "trunk, which has nothing to document"

  def test_lists_a_trunk_with_docs_first = assert_equal [[TRUNK, RELEASE], []], versions(TRUNK, [RELEASE]).then { [it.to_a, it.left_out] }

  def test_leaves_out_a_trunk_without_docs_and_says_so = assert_equal [[RELEASE], [LINE, "v0.1.0"]], versions(BARE, [RELEASE], left_out: ["v0.1.0"]).then { [it.to_a, it.left_out] }

  def test_takes_the_latest_release_for_the_latest_version = assert_equal RELEASE, versions(TRUNK, [PRERELEASE, RELEASE]).latest

  def test_takes_trunk_for_the_latest_version_before_the_first_release = assert_equal TRUNK, versions(TRUNK, [PRERELEASE]).latest

  def test_takes_the_highest_prerelease_for_the_latest_version_without_trunk_s_docs = assert_equal PRERELEASE, versions(BARE, [PRERELEASE]).latest

  def test_has_nothing_at_the_root_when_no_version_has_docs = assert_equal [[], false], versions(BARE, [], latest_folder: RDoculous::SiteFolder::ROOT).then { [it.to_a, it.at_root?] }

  def test_has_the_latest_version_s_docs_at_the_root_with_the_latest_folder_there = assert_predicate versions(TRUNK, [RELEASE], latest_folder: RDoculous::SiteFolder::ROOT), :at_root?

  def test_has_nothing_at_the_root_of_trunk_without_docs = refute_predicate versions(Version.new(label: "trunk", folder: RDoculous::SiteFolder::ROOT, documented: false), [RELEASE]), :at_root?

  def test_has_the_latest_release_alone_with_versions_latest_and_says_nothing_of_trunk = assert_equal [[RELEASE], []], latest_alone(BARE, [RELEASE]).then { [it.to_a, it.left_out] }

  def test_has_nothing_with_versions_latest_before_the_first_release_without_trunk_s_docs = assert_equal [[], [LINE]], latest_alone(BARE, []).then { [it.to_a, it.left_out] }

  private def versions(trunk, releases, left_out: [], latest_folder: RDoculous::LatestFolder::FOLDER, listing: RDoculous::Versions) = listing.new(trunk:, releases: Releases.new(releases, left_out), latest_folder:)

  private def latest_alone(trunk, releases) = versions(trunk, releases, listing: RDoculous::LatestVersion)
end
