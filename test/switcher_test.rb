# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SwitcherTest < Minitest::Test
  Version = Data.define(:label, :folder)

  Link = RDoculous::Switcher::Link

  TRUNK = Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]))
  NEWEST = Version.new("v1.2.1", RDoculous::SiteFolder.new(["v1.2"]))
  OLDER = Version.new("v1.1.0", RDoculous::SiteFolder.new(["v1.1"]))

  Project = Data.define(:versions, :latest)

  def test_links_to_each_version_marking_the_latest_and_the_current_one = assert_equal(
    [Link.new("trunk", RDoculous::SiteFolder.new(["trunk"]), false, true), Link.new("v1.2.1", RDoculous::SiteFolder.new(["v1.2"]), true, false), Link.new("v1.1.0", RDoculous::SiteFolder.new(["v1.1"]), false, false)],
    switcher.links
  )

  def test_marks_no_version_as_current_on_the_site_s_index = assert_equal [false, false, false], switcher(current: nil).links.map(&:current)

  def test_tells_versions_apart_by_their_folders = assert_equal [false, true, false], switcher(current: Version.new("v1.2.0", RDoculous::SiteFolder.new(["v1.2"]))).links.map(&:current)

  def test_shows_another_version_as_current = assert_equal [false, false, true], switcher.showing(OLDER).links.map(&:current)

  def test_lists_a_project_s_versions_with_none_current = assert_equal(
    RDoculous::Switcher.new(versions: [TRUNK, NEWEST], latest: NEWEST, current: nil),
    RDoculous::Switcher.of(Project.new([TRUNK, NEWEST], NEWEST))
  )

  def test_shows_the_current_version_or_the_latest_on_the_site_s_index = assert_equal [TRUNK, NEWEST], [switcher, switcher(current: nil)].map(&:shown)

  def test_tells_whether_the_version_it_shows_is_the_latest = assert_equal [false, true, true], [switcher, switcher(current: NEWEST), switcher(current: nil)].map(&:latest?)

  def test_lists_the_latest_version_and_its_label = assert_equal [[NEWEST], "v1.2.1"], switcher.then { [it.listed_latest, it.latest_label] }

  def test_lists_no_latest_version_when_no_version_has_docs = assert_equal [[], nil], RDoculous::Switcher.new(versions: [], latest: TRUNK, current: nil).then { [it.listed_latest, it.latest_label] }

  def test_offers_a_choice_when_there_are_several_versions = assert_predicate switcher, :offers_choice?

  def test_offers_no_choice_when_there_is_one_version = refute_predicate RDoculous::Switcher.new(versions: [TRUNK], latest: TRUNK, current: TRUNK), :offers_choice?

  def test_links_to_a_version_s_main_page_from_the_site_s_root = assert_equal "v1.1/index.html", Link.new("v1.1.0", RDoculous::SiteFolder.new(["v1.1"]), false, false).href(Pathname("."))

  def test_links_to_a_version_s_main_page_from_a_page_in_a_folder = assert_equal "../../v1.2/index.html", Link.new("v1.2.1", RDoculous::SiteFolder.new(["v1.2"]), false, false).href(Pathname("../.."))

  private def switcher(latest: NEWEST, current: TRUNK) = RDoculous::Switcher.new(versions: [TRUNK, NEWEST, OLDER], latest:, current:)
end
