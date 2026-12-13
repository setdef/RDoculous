# frozen_string_literal: true

require_relative "test_helper"

class SidebarTest < Minitest::Test
  HIDING = RDoculous::Sidebar.new(hidden: %w[AGENTS.md docs/archived/** docs/faq.md].map { RDoculous::PathPattern.new(text: it) }, unsearched: %w[AGENTS.md docs/archived/**].map { RDoculous::PathPattern.new(text: it) })

  def test_shows_a_page_no_hide_pattern_covers = assert HIDING.shows?("docs/guide.md")

  def test_leaves_out_a_page_a_hide_pattern_covers = assert_equal [false, false], %w[AGENTS.md docs/archived/2025/notes.md].map { HIDING.shows?(it) }

  def test_shows_every_page_by_default = assert RDoculous::Sidebar::DEFAULT.shows?("AGENTS.md")

  def test_finds_a_page_no_unsearched_pattern_covers = assert_equal [true, true], %w[docs/guide.md docs/faq.md].map { HIDING.finds?(it) }

  def test_leaves_a_page_an_unsearched_pattern_covers_out_of_the_search = refute HIDING.finds?("docs/archived/2025/notes.md")

  def test_finds_every_page_by_default = assert RDoculous::Sidebar::DEFAULT.finds?("AGENTS.md")

  def test_keeps_the_files_whose_pages_it_shows = assert_equal({ "README.md" => "# Shop\n" }, HIDING.shown("README.md" => "# Shop\n", "docs/archived/old.md" => "# Old\n"))
end
