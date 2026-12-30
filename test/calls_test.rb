# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class CallsTest < Minitest::Test
  GUIDE = RDoculous::Page.new(path: "docs/how-to/README_md.html", title: "How-to guides", file: "docs/how-to/README.md")
  WIDGET = RDoculous::Page.new(path: "examples/bar/README_md.html", title: "BarChart Widget", file: "examples/bar/README.md")
  FORMATTED = RDoculous::Page.new(path: "docs/api_rdoc.html", title: "The <code>Cart</code> &amp; you", file: "docs/api.rdoc")

  def test_humanizes_a_folder_s_name_without_calls = assert_equal "How To", RDoculous::Calls::NONE.folder(%w[docs how-to])

  def test_gives_a_page_its_title_without_calls = assert_equal "How-to guides", GUIDE.anchor_text(RDoculous::Calls::NONE)

  def test_gives_a_folder_a_path_call_s_anchor_text_as_written = assert_equal "detailed info", calls(%(call "docs/reference" "detailed info")).folder(%w[docs reference])

  def test_gives_a_page_a_path_call_s_anchor_text = assert_equal "Start Here", calls(%(call "**/README.md" "Start Here")).then { GUIDE.anchor_text(it) }

  def test_matches_a_path_call_against_the_whole_path_not_the_folders_around_it = assert_equal "How-to guides", calls(%(call "docs/how-to" "Tasks")).then { GUIDE.anchor_text(it) }

  def test_gives_the_anchor_text_of_the_first_path_call_that_matches = assert_equal "First", calls(%(call "docs/*" "First"\ncall "docs/how-to" "Second")).folder(%w[docs how-to])

  def test_escapes_a_path_call_s_anchor_text_for_a_page = assert_equal "Q&amp;A", calls(%(call "**/README.md" "Q&A")).then { GUIDE.anchor_text(it) }

  def test_rewrites_a_folder_s_name_before_humanizing_it = assert_equal "How To", calls(%(call (regex)#"^verif(y|ies)_"# "")).folder(%w[examples verify_how-to])

  def test_applies_every_regex_call_in_order = assert_equal "Everything Else", calls(%(call (regex)#"^verifies_"# ""\ncall (regex)#"everything"# "everything_else")).folder(%w[examples verifies_everything])

  def test_rewrites_with_a_capture = assert_equal "Chart Bar", calls(%(call (regex)#"^(\\w+)_(\\w+)$"# #"\\2_\\1"#)).folder(%w[examples bar_chart])

  def test_rewrites_every_match = assert_equal "BorChort Widget", calls(%(call (regex)#"[aA]"# "o")).then { WIDGET.anchor_text(it) }

  def test_rewrites_a_page_s_title = assert_equal "BarChart", calls(%(call (regex)#" (Widget|Example)$"# "")).then { WIDGET.anchor_text(it) }

  def test_rewrites_the_text_of_a_title_and_escapes_it = assert_equal "The Cart &amp; me", calls(%(call (regex)#"you$"# "me")).then { FORMATTED.anchor_text(it) }

  def test_keeps_a_title_s_formatting_when_no_call_rewrites_it = assert_equal FORMATTED.title, calls(%(call (regex)#"^Nothing"# "")).then { FORMATTED.anchor_text(it) }

  def test_keeps_a_path_call_s_anchor_text_whole_after_it = assert_equal "verify_all", calls(%(call "examples/verify_all" "verify_all"\ncall (regex)#"^verify_"# "")).folder(%w[examples verify_all])

  def test_applies_a_section_s_calls_after_an_earlier_one_at_the_top = assert_equal "Outer", scoped(%(call "docs/*" "Outer"\nsection { call "docs/reference" "Inner" })).folder(%w[docs reference])

  def test_applies_a_section_s_calls_before_a_later_one_at_the_top = assert_equal "Inner", scoped(%(section { call "docs/reference" "Inner" }\ncall "docs/*" "Outer")).folder(%w[docs reference])

  def test_reads_a_path_call_s_pattern_from_a_folder = assert_equal "Detailed Info", under(%(section { call "reference" "Detailed Info" }), %w[docs]).folder(%w[docs reference])

  def test_keeps_a_regex_call_s_pattern_in_a_folder = assert_equal "Info", under(%(section { call (regex)#"^docs"# "info" }), %w[docs]).folder(%w[docs docs])

  private def calls(text) = RDoculous::Calls.of(settings(text).fetch("call"))

  private def scoped(text) = settings(text).then { RDoculous::Calls.of(it.fetch("call")).inside(RDoculous::Call.inside(it.fetch("section").fetch(0), [])) }

  private def under(text, folders) = RDoculous::Calls::NONE.inside(RDoculous::Call.inside(settings(text).fetch("section").fetch(0), folders))

  private def settings(text) = RDoculous::SettingsIn.new(document: Ferro::Kdl::KdlDocument.parse("#{text}\n")).by_name
end
