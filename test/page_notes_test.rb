# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class PageNotesTest < Minitest::Test
  def test_notes_the_href_of_each_link_with_its_page
    notes = RDoculous::PageNotes.new.tap { it.of("doc/guide.html").html(%(<p><a href="a.html">A</a> <a class="x" href="b.html#c">B</a></p>)) }

    assert_equal [["doc/guide.html", "a.html"], ["doc/guide.html", "b.html#c"]], notes.links.map { [it.page, it.href] }
  end

  def test_notes_a_link_that_a_page_repeats_once
    notes = RDoculous::PageNotes.new.tap { |all| %w[b.html a.html b.html].each { all.of("index.html").html(%(<a href="#{it}">X</a>)) } }

    assert_equal %w[b.html a.html], notes.links.map(&:href)
  end

  def test_notes_no_link_for_a_tag_without_an_href = assert_empty RDoculous::PageNotes.new.tap { it.of("a.html").html(%(<a id="x">X</a><img alt="X"><link href="style.css">)) }.links

  def test_notes_each_image_that_the_repository_has_outside_the_project
    notes = RDoculous::PageNotes.new(Parts.gem.surroundings).tap { it.of("doc/guide.html").html(%(<img src="../../../a.png"><source srcset="../../../b.png 2x, c.png"><video src="../../../d.mp4"></video><img src="../../../../x.png">)) }

    assert_equal ["../../../a.png, which is outside the project's root", "../../../b.png, which is outside the project's root", "c.png, which leads nowhere", "../../../d.mp4, which is outside the project's root", "../../../../x.png, which leads nowhere"], notes.links.map { it.to_s.delete_prefix("doc/guide.html shows ") }
  end

  def test_notes_a_link_and_an_image_that_lead_to_a_withheld_file = assert_equal(
    ["../.env", "../.keys/a.png"].map { RDoculous::WithheldLink.new(page: "doc/guide.html", href: it) } + [RDoculous::Link.new(page: "doc/guide.html", href: ".gone")],
    RDoculous::PageNotes.new(RDoculous::Surroundings::NONE, WITHHOLDING).tap { it.of("doc/guide.html").html(%(<a href="../.env">E</a><img src="../.keys/a.png"><a href=".gone">G</a>)) }.links
  )

  WITHHOLDING = RDoculous::PublishableFiles.new(listed: %w[.env .keys/a.png .github/NOTES.md README.md], sources: RDoculous::Sources::DEFAULT, withheld: RDoculous::WithheldFiles.new(doubtful: RDoculous::HiddenFiles, documented: %w[.github/NOTES.md README.md]))

  def test_withholds_a_hidden_file_from_a_link_and_not_from_a_setting = assert_equal [%w[.github/NOTES.md README.md], WITHHOLDING.listed], [WITHHOLDING.among(WITHHOLDING.listed).sort, WITHHOLDING.given(WITHHOLDING.listed)]

  def test_notes_each_image_and_nothing_else_that_a_tag_loads_or_names = assert_equal(
    %w[a.png b.png c.png d.png].map { RDoculous::Image.new(page: "index.html", href: it) },
    RDoculous::PageNotes.new.tap { it.of("index.html").html(%(<img src="a.png" srcset="b.png 1x, c.png 2x" longdesc="a.txt"><source srcset="d.png"><video src="e.mp4"></video><q cite="f.html">Q</q>)) }.links
  )

  def test_notes_the_id_of_each_tag_and_the_name_of_each_link_as_anchors_of_the_page
    notes = RDoculous::PageNotes.new.tap { it.of("doc/guide.html").html(%(<h2 id="install">I</h2><a name="old"></a><input name="query">)) }

    assert_equal({ "doc/guide.html" => Set["install", "old"] }, notes.anchors)
  end

  def test_notes_the_anchors_a_page_is_given = assert_equal Set["a", "b", "c"], RDoculous::PageNotes.new.tap { it.of("a.html").anchor("a", "b"); it.of("a.html").anchor("c") }.anchors["a.html"]

  def test_notes_the_anchors_of_each_page_it_is_given
    notes = RDoculous::PageNotes.new.anchor_all("a.html" => %w[x y], "b.html" => %w[z])

    assert_equal({ "a.html" => Set["x", "y"], "b.html" => Set["z"] }, notes.anchors)
    assert_equal notes, notes.anchor_all({})
  end

  def test_returns_the_text_it_reads = assert_equal %(<a href="a.html">A</a>), RDoculous::PageNotes.new.of("a.html").html(%(<a href="a.html">A</a>))
end
