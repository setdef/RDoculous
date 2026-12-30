# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class GemListTextTest < Minitest::Test
  Entry = RDoculous::GemSet::Entry

  CART = Entry.new(name: "Shop Cart", summary: "Fills a *cart*.", latest_version: "v1.2.0", folder: "shop cart")
  API = Entry.new(name: "shop-api", summary: nil, latest_version: "trunk", folder: "shop-api")
  OLD = Entry.new(name: "Old", summary: nil, latest_version: nil, folder: "old")

  def test_lists_the_gems_by_name_with_their_versions_and_summaries = assert_equal(
    "# Shop documentation\n\n- [Old](old/index.md)\n- [Shop Cart](shop%20cart/index.md) (v1.2.0): Fills a \\*cart\\*.\n- [shop-api](shop-api/index.md) (trunk)\n",
    text("index.md")
  )

  def test_leads_from_the_list_for_agents_to_each_gem_s = assert_equal %w[old/llms.txt shop%20cart/llms.txt shop-api/llms.txt], text("llms.txt").scan(/\]\(([^)]+)\)/).flatten

  def test_is_named_for_the_folder_without_a_name = assert_equal "shop", list_of("/src/shop", RDoculous::Settings::DEFAULT, []).name

  private def text(path) = RDoculous::GemSet::ListText.new(list:, path:).text

  private def list = list_of("/src/x", RDoculous::Settings::DEFAULT.with(name: "Shop"), [API, CART, OLD])

  Set = Data.define(:root, :settings) do
    def outside = self
  end

  private def list_of(root, settings, entries) = RDoculous::GemSet::List.new(set: Set.new(root, settings), entries:)
end
