# frozen_string_literal: true

require "stringio"
require_relative "test_helper"

class RDocOutputTest < Minitest::Test
  FOLDER = "/tmp/rdoculous-stage"

  def setup = @err = StringIO.new

  def test_sends_what_rdoc_prints_on_standard_output_to_the_error_stream_with_the_version
    relay { puts "doc/a_rdoc.html: `rdoc-ref:Gone` can't be resolved for `Gone`" }

    assert_equal "rdoculous: v1.2.3: doc/a_rdoc.html: `rdoc-ref:Gone` can't be resolved for `Gone`\n", @err.string
  end

  def test_sends_what_rdoc_prints_on_standard_error_to_the_error_stream_with_the_version
    relay { warn_on_stderr "rdoc can't parse the file" }

    assert_equal "rdoculous: v1.2.3: rdoc can't parse the file\n", @err.string
  end

  def test_names_a_page_by_its_path_in_the_project_and_not_in_the_folder_it_was_staged_in
    relay { warn_on_stderr "Couldn't find file to include 'a.txt' from #{FOLDER}/doc/a.rdoc" }

    assert_equal "rdoculous: v1.2.3: Couldn't find file to include 'a.txt' from doc/a.rdoc\n", @err.string
  end

  def test_keeps_the_order_of_what_goes_to_each_stream
    relay do
      puts "first"
      warn_on_stderr "second"
      puts "third"
    end

    assert_equal %w[first second third], @err.string.lines.map { it.delete_prefix("rdoculous: v1.2.3: ").chomp }
  end

  def test_leaves_out_blank_lines
    relay { warn_on_stderr "", "note", "" }

    assert_equal "rdoculous: v1.2.3: note\n", @err.string
  end

  def test_says_nothing_when_rdoc_prints_nothing
    relay { nil }

    assert_equal "", @err.string
  end

  def test_gives_back_what_the_block_gives = assert_equal(:done, relay { :done })

  def test_says_what_rdoc_printed_before_it_stopped_and_lets_the_error_go_on
    assert_raises(RuntimeError) { relay { puts "before"; raise "stop" } }

    assert_equal "rdoculous: v1.2.3: before\n", @err.string
  end

  def test_gives_standard_output_and_error_back
    out, err = $stdout, $stderr
    relay { nil }

    assert_same out, $stdout
    assert_same err, $stderr
  end

  def test_gives_standard_output_and_error_back_after_an_error
    out, err = $stdout, $stderr
    assert_raises(RuntimeError) { relay { raise "stop" } }

    assert_same out, $stdout
    assert_same err, $stderr
  end

  # Standard error as RDoc writes it, which isn't Kernel#warn: that goes by
  # Warning, which the tests make raise.
  private def warn_on_stderr(*lines) = $stderr.print(lines.map { "#{it}\n" }.join)

  private def relay(&) = RDoculous::RDocOutput.new(folder: FOLDER, label: "v1.2.3", err: @err).relay(&)
end
