# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class NamingTest < Minitest::Test
  README = RDoculous::Page.new(path: "examples/app_all_events/README_md.html", title: "Every <code>Terminal</code> Event", file: "examples/app_all_events/README.md")
  ODD = RDoculous::Page.new(path: "examples/q_a/a_b_md.html", title: "Odd", file: "examples/q_a/a&b.md")

  FILES = RDoculous::Naming::Files.new(calls: RDoculous::Calls::NONE)

  def test_names_a_folder_by_its_name_as_written_in_files_mode = assert_equal "app_all_events", FILES.folder(%w[examples app_all_events])

  def test_names_a_page_by_its_file_s_name_in_files_mode = assert_equal "README.md", FILES.page(README)

  def test_escapes_a_page_s_file_name_in_files_mode = assert_equal "a&amp;b.md", FILES.page(ODD)

  def test_gives_a_folder_a_path_call_s_anchor_text_in_files_mode = assert_equal "All Events App", files(%(call "examples/app_all_events" "All Events App")).folder(%w[examples app_all_events])

  def test_gives_a_page_a_path_call_s_anchor_text_escaped_in_files_mode = assert_equal "Q&amp;A", files(%(call "**/README.md" "Q&A")).page(README)

  def test_rewrites_a_folder_s_name_without_humanizing_it_in_files_mode = assert_equal "all_events", files(%(call (regex)#"^app_"# "")).folder(%w[examples app_all_events])

  def test_rewrites_a_page_s_file_name_not_its_title_in_files_mode = assert_equal "README.markdown", files(%(call (regex)#"\\.md$"# ".markdown")).page(README)

  def test_closes_the_other_sections_on_a_page_in_files_mode = assert_equal true, FILES.closes_other_sections?

  def test_leaves_the_other_sections_open_on_a_page_in_pages_mode = assert_equal false, RDoculous::Naming::PAGES.closes_other_sections?

  def test_reads_files_mode = assert_equal FILES, RDoculous::Naming.of("files", RDoculous::Calls::NONE)

  def test_reads_pages_mode = assert_equal RDoculous::Naming::PAGES, RDoculous::Naming.of("pages", RDoculous::Calls::NONE)

  def test_names_by_pages_without_a_mode = assert_equal RDoculous::Naming::PAGES, RDoculous::Naming.of(nil, RDoculous::Calls::NONE)

  private def files(text) = RDoculous::Naming::Files.new(calls: RDoculous::Calls.of(RDoculous::SettingsIn.new(document: Ferro::Kdl::KdlDocument.parse(text)).by_name.fetch("call")))
end
