# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class HoldersTest < Minitest::Test
  README = RDoculous::Page.new(path: "demos/README_md.html", title: "Demos", file: "demos/README.md")
  TODO = RDoculous::Page.new(path: "demos/app_todo/README_md.html", title: "Todo", file: "demos/app_todo/README.md")
  CHAT = RDoculous::Page.new(path: "demos/app_chat/README_md.html", title: "Chat", file: "demos/app_chat/README.md")
  BAR = RDoculous::Page.new(path: "demos/widgets/barchart_md.html", title: "Bar", file: "demos/widgets/barchart.md")

  SECTION = RDoculous::Folder.new(path: %w[demos], pages: [README, TODO, BAR, CHAT], called: "Examples")

  def test_leaves_a_folder_whole_without_groups = assert_equal SECTION, RDoculous::Holders::NONE.gather(SECTION)

  def test_lists_the_groups_in_the_order_given = assert_equal %w[Widgets Applications], gather(group("demos/widgets/**"), group("demos/app_*", title: "Applications")).groups.map(&:anchor_text)

  def test_lists_a_page_in_its_group_in_the_order_the_pages_come = assert_equal [TODO, CHAT], gather(group("demos/app_*")).groups.fetch(0).pages

  def test_lists_a_page_in_the_first_group_whose_pattern_covers_it = assert_equal [[README, TODO, BAR, CHAT], []], gather(group("demos/**", title: "All"), group("demos/app_*")).groups.then { |groups| [groups.fetch(0).pages, groups.drop(1)] }

  def test_keeps_the_pages_no_group_lists_in_the_folder = assert_equal [README, BAR], gather(group("demos/app_*")).pages

  def test_keeps_the_folder_s_place_and_anchor_text = assert_equal [%w[demos], "Examples"], gather(group("demos/app_*")).then { [it.path, it.anchor_text] }

  def test_leaves_out_a_group_that_lists_no_page = assert_equal %w[App], gather(group("demos/tutorials/**"), group("demos/app_*")).groups.map(&:anchor_text)

  def test_lists_a_group_given_twice_once = assert_equal 1, gather(group("demos/app_*"), group("demos/app_*")).groups.size

  def test_shows_a_group_s_pages_without_the_folders_that_hold_them_all = assert_equal [%w[demos widgets], [BAR]], gather(group("demos/widgets/**")).groups.fetch(0).then { [it.path, it.own_pages] }

  def test_shows_a_group_s_pages_in_the_folders_after_its_pattern_s_first_wildcard = assert_equal [%w[demos app_todo], %w[demos app_chat]], gather(group("demos/app_*")).groups.fetch(0).folders.map(&:path)

  def test_finds_the_first_holder_whose_pattern_covers_a_path = assert_equal ["demos/app_*", nil], %w[demos/app_todo/README.md docs/README.md].map { RDoculous::Holders.new(all: [group("demos/app_*"), group("demos/**")]).holder(it)&.pattern&.text }

  def test_selects_a_file_as_the_first_holder_whose_pattern_covers_it_does = assert_equal [true, false, false, true], %w[demos/app_todo/README.md demos/app_todo/notes.txt demos/app_todo/app.rb demos/widgets/barchart.rb].map { RDoculous::Holders.new(all: [group("demos/app_*"), group("demos/**", file_rules: RDoculous::FileRules.new(listed: RUBY))]).selects?(it) }

  def test_selects_no_file_that_no_holder_covers = assert_same false, RDoculous::Holders.new(all: [group("demos/app_*")]).selects?("docs/README.md")

  def test_has_the_patterns_of_its_holders_in_order = assert_equal %w[demos/app_* demos/**], RDoculous::Holders.new(all: [group("demos/app_*"), group("demos/**")]).patterns.map(&:text)

  RUBY = RDoculous::FileTypes.new(extensions: %w[.rb])

  private def gather(*groups) = RDoculous::Holders.new(all: groups).gather(SECTION)

  private def group(pattern, title: nil, file_rules: RDoculous::FileRules::DEFAULT) = RDoculous::Section.new(title:, pattern: RDoculous::PathPattern.new(text: pattern), file_rules:)
end
