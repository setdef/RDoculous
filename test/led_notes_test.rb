# frozen_string_literal: true

require_relative "test_helper"

class LedNotesTest < Minitest::Test
  def test_leads_each_link_and_anchor_from_the_folder
    notes = RDoculous::PageNotes.new.tap { it.html("doc/guide.html", %(<h2 id="install">I</h2><a href="a.html">A</a>)) }
    led = RDoculous::LedNotes.new(notes:, folder: "v1.2")

    assert_equal [["v1.2/doc/guide.html", "a.html"]], led.links.map { [it.page, it.href] }
    assert_equal({ "v1.2/doc/guide.html" => Set["install"] }, led.anchors)
  end

  def test_leaves_the_paths_as_they_are_for_a_version_at_the_site_s_root
    notes = RDoculous::PageNotes.new.tap { it.html("doc/guide.html", %(<h2 id="install">I</h2><a href="a.html">A</a>)) }
    led = RDoculous::LedNotes.new(notes:, folder: ".")

    assert_equal [["doc/guide.html", "a.html"]], led.links.map { [it.page, it.href] }
    assert_equal({ "doc/guide.html" => Set["install"] }, led.anchors)
  end

  def test_notes_the_ids_of_the_class_pages_of_a_store_too
    store = RDoc::Store.new(RDoc::Options.new)
    shop = store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop")
    store.page_notes.anchor("Shop.html", "prices")

    assert_equal Set["prices", *RDoculous::ClassAnchors.new(shop).to_a], RDoculous::LedNotes.of(store, "v1.2").anchors.fetch("v1.2/Shop.html")
  end
end
