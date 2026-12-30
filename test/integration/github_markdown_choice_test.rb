# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "../test_helper"

class GitHubMarkdownChoiceTest < Minitest::Test
  def setup = @folder = Dir.mktmpdir("rdoculous-github-markdown-choice-test-")

  def teardown = FileUtils.rm_rf(@folder)

  def test_takes_a_markdown_file_for_text_whatever_its_bytes = refute RDoc::Parser.binary?(write("menu.md", "# Caf\xE9\0\n".b))

  def test_takes_any_other_file_for_binary_as_rdoc_does = assert RDoc::Parser.binary?(write("logo.png", "\0\0".b))

  def test_parses_a_markdown_file_with_github_s_markdown = assert_instance_of RDoculous::GitHubMarkdown::Parser, parser("guide.md")

  def test_parses_a_markdown_file_whose_extension_is_in_capitals_too = assert_instance_of RDoculous::GitHubMarkdown::Parser, parser("GUIDE.MD")

  def test_parses_a_file_that_ends_in_markdown_with_github_s_markdown_too = assert_equal [RDoculous::GitHubMarkdown::Parser] * 2, %w[guide.markdown GUIDE.MARKDOWN].map { parser(it).class }

  def test_takes_a_file_that_ends_in_markdown_for_text_whatever_its_bytes = refute RDoc::Parser.binary?(write("menu.markdown", "# Caf\xE9\0\n".b))

  def test_leaves_a_translation_of_a_markdown_file_to_rdoc = assert_equal [RDoc::Parser::Markdown] * 2, %w[guide.md.ja guide.markdown.ja].map { parser(it).class }

  def test_leaves_a_file_with_another_ending_of_github_s_to_rdoc = assert_instance_of RDoc::Parser::Simple, parser("notes.mkd")

  def test_leaves_another_file_to_rdoc = assert_instance_of RDoc::Parser::Simple, parser("guide.rdoc")

  def test_leaves_a_file_whose_name_only_holds_md_to_rdoc = refute_instance_of RDoculous::GitHubMarkdown::Parser, parser("guide.md.rdoc")

  private def parser(name)
    options = RDoc::Options.new
    top_level = RDoc::Store.new(options).add_file(write(name, "# Guide\n"), relative_name: name)
    RDoc::Parser.for(top_level, "# Guide\n", options, RDoc::Stats.new(top_level.store, 1, 0))
  end

  private def write(name, bytes) = File.join(@folder, name).tap { File.binwrite(it, bytes) }
end
