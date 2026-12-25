# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SidebarTest < Minitest::Test
  HIDING = RDoculous::Sidebar.new(hidden: %w[AGENTS.md docs/archived/** docs/faq.md].map { RDoculous::PathPattern.new(text: it) })

  SECTIONS = RDoculous::Sections.new(all: [RDoculous::Section.new(title: "Docs", pattern: RDoculous::PathPattern.new(text: "docs/**"))])

  def test_lists_a_page_no_hide_pattern_covers = assert_equal [["docs/guide.md"]], listed(HIDING, "docs/guide.md")

  def test_leaves_out_a_page_a_hide_pattern_covers = assert_empty listed(HIDING, "AGENTS.md", "docs/archived/2025/notes.md")

  def test_lists_every_page_by_default = assert_equal [["AGENTS.md"]], listed(RDoculous::Sidebar::DEFAULT, "AGENTS.md")

  def test_lists_the_pages_in_its_sections = assert_equal [["docs/guide.md"], ["README.md"]], listed(HIDING.with(sections: SECTIONS), "README.md", "docs/guide.md", "docs/faq.md")

  private def listed(sidebar, *files) = sidebar.folders(files.map { RDoculous::Page.new(path: "#{it}.html", title: it, file: it) }).map { it.pages.map(&:file) }
end
