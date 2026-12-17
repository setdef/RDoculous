# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require_relative "test_helper"

class RecordFileTest < Minitest::Test
  def setup
    @folder = Dir.mktmpdir("rdoculous-record-file-test-")
    @path = File.join(@folder, "record")
    @record = RDoculous::RecordFile.new(@path)
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_reads_the_map_it_wrote
    @record.write({ "/srv/a\nb" => "1", "/srv/c" => "" })

    assert_equal({ "/srv/a\nb" => "1", "/srv/c" => "" }, @record.read)
  end

  def test_reads_a_missing_file_as_an_empty_map = assert_empty(@record.read)

  def test_reads_an_empty_file_as_an_empty_map
    File.binwrite(@path, "")

    assert_empty @record.read
  end

  # A link to the file holds what a reader that opened it before the write
  # holds: the file as it was.
  def test_leaves_the_file_that_a_reader_opened_before_a_write_whole
    @record.write({ "/srv/a" => "1" })
    File.link(@path, earlier = File.join(@folder, "earlier"))
    @record.write({ "/srv/a" => "1", "/srv/b" => "2" })

    assert_equal "/srv/a\0001\0", File.binread(earlier)
  end

  def test_leaves_nothing_beside_the_file
    @record.write({ "/srv/a" => "1" })

    assert_equal %w[record], Dir.children(@folder)
  end

  def test_leaves_nothing_beside_the_file_when_it_can_t_replace_it
    FileUtils.mkdir_p(File.join(@path, "inside"))
    assert_raises(RDoculous::Error) { @record.write({ "/srv/a" => "1" }) }

    assert_equal %w[record], Dir.children(@folder)
  end

  def test_says_what_to_do_with_a_file_cut_short_inside_a_value = assert_cut_short("/srv/a\0001")

  def test_says_what_to_do_with_a_file_cut_short_after_a_path = assert_cut_short("/srv/a\0")

  def test_says_what_to_do_with_a_file_cut_short_inside_a_path = assert_cut_short("/srv/a\0001\0/srv")

  private def assert_cut_short(bytes)
    File.binwrite(@path, bytes)
    error = assert_raises(RDoculous::Error) { @record.read }

    assert_equal "#{@path}: cut short, or not a record that RDoculous wrote; delete it, and the next build starts an empty record", error.message
  end
end
