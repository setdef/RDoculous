# frozen_string_literal: true

require_relative "test_helper"

class GitHubMarkdownChoiceTest < Minitest::Test
  def setup = @folder = Dir.mktmpdir("rdoculous-github-markdown-choice-test-")

  def teardown = FileUtils.rm_rf(@folder)

  def test_takes_a_markdown_file_for_text_whatever_its_bytes = refute RDoc::Parser.binary?(write("menu.md", "# Caf\xE9\0\n".b))

  def test_takes_any_other_file_for_binary_as_rdoc_does = assert RDoc::Parser.binary?(write("logo.png", "\0\0".b))

  private def write(name, bytes) = File.join(@folder, name).tap { File.binwrite(it, bytes) }
end
