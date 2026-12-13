# frozen_string_literal: true

require_relative "test_helper"

class SwitcherTest < Minitest::Test
  Version = Data.define(:label, :folder)

  Link = RDoculous::Switcher::Link

  TRUNK = Version.new("trunk", "trunk")
  NEWEST = Version.new("v1.2.1", "v1.2")
  OLDER = Version.new("v1.1.0", "v1.1")
  AT_ROOT = Version.new("trunk", ".")

  Project = Data.define(:versions, :latest)

  def test_links_to_each_version_marking_the_latest_and_the_current_one = assert_equal(
    [Link.new("trunk", "trunk", false, true), Link.new("v1.2.1", "v1.2", true, false), Link.new("v1.1.0", "v1.1", false, false)],
    switcher.links
  )

  def test_marks_no_version_as_current_on_the_site_s_index = assert_equal [false, false, false], switcher(current: nil).links.map(&:current)

  def test_tells_versions_apart_by_their_folders = assert_equal [false, true, false], switcher(current: Version.new("v1.2.0", "v1.2")).links.map(&:current)

  def test_shows_another_version_as_current = assert_equal [false, false, true], switcher.showing(OLDER).links.map(&:current)

  def test_lists_a_project_s_versions_with_none_current = assert_equal(
    RDoculous::Switcher.new(versions: [TRUNK, NEWEST], latest: NEWEST, current: nil),
    RDoculous::Switcher.of(Project.new([TRUNK, NEWEST], NEWEST))
  )

  def test_offers_a_choice_when_there_are_several_versions = assert_predicate switcher, :offers_choice?

  def test_offers_no_choice_when_there_is_one_version = refute_predicate RDoculous::Switcher.new(versions: [TRUNK], latest: TRUNK, current: TRUNK), :offers_choice?

  def test_links_to_a_version_s_main_page_from_the_site_s_root = assert_equal "v1.1/index.html", Link.new("v1.1.0", "v1.1", false, false).href(Pathname("."))

  def test_links_to_a_version_s_main_page_from_a_page_in_a_folder = assert_equal "../../v1.2/index.html", Link.new("v1.2.1", "v1.2", false, false).href(Pathname("../.."))

  def test_leads_to_the_site_s_root_from_a_page_in_a_version_s_folder = assert_equal Pathname("../.."), switcher.site_root(Pathname(".."))

  def test_leads_to_the_site_s_root_from_a_page_of_a_version_at_the_root = assert_equal Pathname(".."), switcher(current: AT_ROOT).site_root(Pathname(".."))

  def test_leads_to_the_site_s_root_from_the_site_s_index = assert_equal Pathname("."), switcher(current: nil).site_root(Pathname("."))

  def test_links_to_the_main_page_of_a_version_at_the_root = assert_equal "../index.html", Link.new("trunk", ".", false, false).href(Pathname(".."))

  private def switcher(latest: NEWEST, current: TRUNK) = RDoculous::Switcher.new(versions: [TRUNK, NEWEST, OLDER], latest:, current:)
end
