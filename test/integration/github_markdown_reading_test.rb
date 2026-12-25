# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "../test_helper"

class GitHubMarkdownReadingTest < Minitest::Test
  def setup = @folder = Dir.mktmpdir("rdoculous-github-markdown-reading-test-")

  def teardown = FileUtils.rm_rf(@folder)

  def test_reads_a_markdown_file_that_isn_t_utf_8_with_replacement_characters = assert_equal "# Caf�\n", read("menu.md", "# Caf\xE9\n".b)

  def test_reads_a_markdown_file_whatever_the_case_of_its_extension = assert_equal "# Caf�\n", read("MENU.MD", "# Caf\xE9\n".b)

  def test_reads_any_other_file_as_rdoc_does = assert_equal "= Menu\n", read("menu.rdoc", "\xEF\xBB\xBF= Menu\n".b)

  private def read(name, bytes) = RDoc::Encoding.read_file(write(name, bytes), Encoding::UTF_8)

  private def write(name, bytes) = File.join(@folder, name).tap { File.binwrite(it, bytes) }
end
