# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class GemspecTest < Minitest::Test
  def test_has_the_summary_that_the_gemspec_gives = assert_equal "Sells tea.", summary(%(Gem::Specification.new do |spec|\n  spec.name = "shop"\n  spec.summary = "Sells tea."\nend\n))

  def test_has_the_last_summary_that_the_gemspec_gives = assert_equal "Sells cups.", summary(%(spec.summary = "Sells tea."\nspec.summary = "Sells cups."))

  def test_puts_a_summary_of_several_lines_on_one = assert_equal "Sells tea, and cups.", summary(%(spec.summary = "Sells tea,\n  and cups.\n"))

  def test_has_no_summary_that_isn_t_one_string_written_out = ['File.read("SUMMARY")', "\"Sells \#{TEA}.\"", "SUMMARY", '"Sells " "tea."'].each { assert_nil summary("spec.summary = #{it}"), it }

  def test_has_no_summary_without_one = assert_nil summary(%(spec.name = "shop"))

  def test_reads_a_gemspec_that_isn_t_ruby_without_an_error = assert_nil summary("spec.summary =")

  def test_reads_the_bytes_of_a_file_as_utf_8 = assert_equal "Th\u00E9 \u2014 tea.", summary(%(spec.summary = "Th\u00E9 \u2014 tea.").b)

  def test_reads_a_file_in_the_encoding_it_names = assert_equal "Th\u00E9.", RDoculous::MarkdownFiles::Manuscript.new(blocks: [RDoculous::MarkdownFiles::Nodes.sentence(summary("# encoding: iso-8859-1\nspec.summary = \"Th\xE9.\"".b))]).text.chomp

  def test_replaces_a_byte_that_is_no_text = assert_equal "Th\uFFFD.", summary("spec.summary = \"Th\xE9.\"".b)

  private def summary(text) = RDoculous::Gemspec.new(text:).summary
end
