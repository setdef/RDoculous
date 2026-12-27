# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class LedNotesTest < Minitest::Test
  def test_leads_each_link_lookalike_and_anchor_from_the_folder
    notes = RDoculous::PageNotes.new.tap { it.of("doc/guide.html").tap { |page| page.html(%(<h2 id="install">I</h2><a href="a.html">A</a>)) }.lookalike(%(<a href="i">row</a>), "row[i]") }
    led = RDoculous::LedNotes.new(notes:, folder: RDoculous::SiteFolder.new(["v1.2"]), files: RDoculous::MarkdownFiles::PageFiles::NONE)

    assert_equal [["v1.2/doc/guide.html", "a.html"]], led.links.map { [it.page, it.href] }
    assert_equal ["v1.2/doc/guide.html: row[i]"], led.lookalikes.map(&:to_s)
    assert_equal({ "v1.2/doc/guide.html" => Set["install"] }, led.anchors)
  end

  def test_notes_the_ids_of_the_class_pages_of_a_store_too
    store = RDoc::Store.new(RDoc::Options.new)
    shop = store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop")
    store.page_notes.of("Shop.html").anchor("prices")

    assert_equal Set["prices", *RDoculous::ClassAnchors.new(shop).to_a], RDoculous::LedNotes.of(store, RDoculous::SiteFolder.new(["v1.2"]), RDoculous::MarkdownFiles::PageFiles::NONE).anchors.fetch("v1.2/Shop.html")
  end
end
