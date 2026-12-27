# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class MarkdownStandingTest < Minitest::Test
  NoOptions = Data.define do
    def title = nil
    def canonical_root = nil
  end
  Version = Data.define(:label, :folder, :released?) { def rdoc_options = NoOptions.new }
  Notes = Data.define(:files)

  def self.folder(*names) = RDoculous::SiteFolder.new(names)

  TRUNK = Version.new("trunk", folder("trunk"), false)
  NEWEST = Version.new("v1.1.0", folder("v1.1"), true)
  OLDER = Version.new("v1.0.0", folder("v1.0"), true)

  FILES = { "Cart.html" => "Cart.md", "doc/50% off_md.html" => "doc/50%25%20off_md.md", "doc/tour_md.html" => "doc/tour_md.html" }.freeze

  def test_leads_a_page_of_another_release_to_the_same_page_of_the_latest = assert_equal ". The latest version is v1.1.0: read [this page for v1.1.0](../v1.1/Cart.md).", line(OLDER, "Cart.html")

  def test_leads_a_page_in_a_folder_there_with_its_name_escaped = assert_equal ". The latest version is v1.1.0: read [this page for v1.1.0](../../v1.1/doc/50%25%20off_md.md).", line(OLDER, "doc/50% off_md.html")

  def test_leads_to_the_page_itself_when_it_has_no_markdown_file = assert_includes line(OLDER, "doc/tour_md.html"), "(../../v1.1/doc/tour_md.html)"

  def test_leads_a_page_that_the_latest_version_lacks_to_its_list_of_pages = assert_equal ". The latest version is v1.1.0, whose docs don't have this page: read [the list of their pages](../../v1.1/llms.txt).", line(OLDER, "doc/old_md.html")

  def test_says_that_trunk_is_unreleased_before_leading_to_the_latest_release = assert_equal ". This page documents unreleased code. The latest version is v1.1.0: read [this page for v1.1.0](../v1.1/Cart.md).", line(TRUNK, "Cart.html")

  def test_says_only_that_trunk_is_unreleased_when_it_is_the_latest_version = assert_equal ". This page documents unreleased code.", line(TRUNK, "Cart.html", latest: TRUNK)

  def test_says_nothing_of_the_latest_release = assert_empty line(NEWEST, "Cart.html")

  def test_says_nothing_of_the_latest_release_in_another_folder = assert_empty line(NEWEST, "Cart.html", folder: RDoculous::LatestFolder::FOLDER)

  def test_leads_from_docs_at_the_site_s_root = assert_includes line(TRUNK.with(folder: RDoculous::SiteFolder::ROOT), "Cart.html"), "(v1.1/Cart.md)"

  def test_leads_to_docs_at_the_site_s_root = assert_includes line(OLDER, "Cart.html", latest: NEWEST.with(folder: RDoculous::SiteFolder::ROOT)), "(../Cart.md)"

  private def line(version, page, latest: NEWEST, folder: version.folder)
    switcher = RDoculous::Switcher.new(versions: [TRUNK, latest, OLDER], latest:, current: nil)
    look = RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:).knowing(Notes.new(RDoculous::MarkdownFiles::PageFiles.new(FILES))).showing(version, folder)
    nodes = RDoculous::MarkdownFiles::Standing.new(look:).nodes(page)
    RDoculous::MarkdownFiles::Manuscript.new(blocks: [RDoculous::MarkdownFiles::Nodes.paragraph(nodes)]).text.strip
  end
end
