# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require_relative "test_helper"

class OutputFolderTest < Minitest::Test
  def setup
    @parent = Dir.mktmpdir("rdoculous-output-folder-test-")
    @path = File.join(@parent, "public")
  end

  def teardown = FileUtils.rm_rf(@parent)

  def test_puts_what_the_block_wrote_in_its_place_and_leaves_nothing_beside_it
    RDoculous::OutputFolder.new(@path).replace { File.write(File.join(it, "index.html"), "The site.") }

    assert_equal "The site.", File.read(File.join(@path, "index.html"))
    assert_equal %w[public], Dir.children(@parent)
  end

  def test_leaves_nothing_beside_it_when_the_block_raises
    assert_raises(RDoculous::Error) { RDoculous::OutputFolder.new(@path).replace { raise RDoculous::Error, "RDoc failed" } }

    assert_empty Dir.children(@parent)
  end
end
