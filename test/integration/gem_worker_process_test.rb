# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/gem_repository"

class GemWorkerProcessTest < Minitest::Test
  def setup
    @folder = Dir.mktmpdir("rdoculous-worker-test-")
    @work = RDoculous::GemSet::WorkFolder.in(@folder, 0)
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_gives_the_status_and_keeps_what_the_process_prints_in_order
    process = start(%($stdout.sync = true\nputs ARGV.first\nwarn "é"\nputs "end"\nexit 3\n))

    assert_equal 3, process.wait.exitstatus
    assert_equal ["build-gem", "é", "end"], @work.lines
  end

  def test_has_the_process_put_temporary_files_into_its_folder
    start(%(require "tmpdir"\nputs Dir.tmpdir\n)).wait

    assert_equal [File.realpath(@work.path)], @work.lines.map { File.realpath(it) }
  end

  # Without the stop, the process would sleep for longer than a test may take.
  def test_stops_a_process_that_holds_the_line
    process = start(%(require #{lib.inspect}\n$stdout.sync = true\nRDoculous::GemSet::Lifeline.new(input: $stdin, ending: -> { exit!(7) }).hold { puts("ready").then { sleep(600) } }\n))
    sleep 0.01 until File.exist?(@work.log) && @work.lines.include?("ready")
    process.stop

    assert_equal 7, process.wait.exitstatus
  end

  def test_ends_only_once_nobody_can_write_to_the_line = IO.pipe do |input, output|
    ended = Queue.new
    RDoculous::GemSet::Lifeline.new(input:, ending: -> { ended << true }).hold do
      assert_nil ended.pop(timeout: 0.05)
      output.close

      assert ended.pop(timeout: 60)
    end
  end

  def test_builds_the_site_of_one_gem_and_leaves_its_counts
    with_job { |repository| assert_equal [0, ""], build_gem.then { [it.first, it.last] }, repository.root }

    assert_match(/\A\nFiles: +2\n/, @work.report.read.fetch(:counts))
    assert_equal ["building trunk"], @said
    assert_equal %w[created.rid index.html index.md latest llms.txt rdoculous.json trunk], Dir.children(File.join(@folder, "cart")).sort
  end

  def test_leaves_what_is_wrong_when_it_can_t_build
    with_job(readme: "# Cart\n\n[Gone](gone.md)\n") { assert_equal 0, build_gem.first }

    assert_equal "trunk/README_md.html links to gone.md, which leads nowhere\ntrunk/index.html links to gone.md, which leads nowhere", @work.report.read.fetch(:error).gsub("./", "")
  end

  private def lib = File.expand_path("../../lib/rdoculous", __dir__)

  private def start(text)
    program = File.join(@folder, "program.rb")
    File.write(program, text)
    RDoculous::GemSet::WorkerProcess.start(@work, program:)
  end

  private def with_job(readme: "# Cart\n")
    repository = GemRepository.of(%(gems "gems/*"\n), cart: "")
    repository.write("gems/cart/README.md" => readme).commit
    @work.job.write({ name: "cart", folder: "gems/cart", site: File.join(@folder, "cart"), origin: { root: repository.root, config: nil, output: File.join(@folder, "public") } })
    yield repository
  ensure
    repository&.delete
  end

  # The other end of the input stays open, so the test isn't what ends.
  private def build_gem = IO.pipe do |input, _output|
    streams = [StringIO.new, StringIO.new]
    status = RDoculous::CommandLine.new(out: streams.first, err: streams.last, folder: @folder, input:).run(["build-gem", @work.path])
    @said = streams.last.string.lines(chomp: true).map { it.delete_prefix("rdoculous: ") }
    [status, streams.first.string]
  end
end
