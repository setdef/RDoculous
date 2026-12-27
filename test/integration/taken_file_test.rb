# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require_relative "../test_helper"

class TakenFileTest < Minitest::Test
  # Another program, which has files open until a build pauses.
  class Program
    def initialize = @files = []

    def open(path) = @files << File.open(path)

    def sleep(_seconds) = @files.each(&:close)
  end

  # Refuses to put a file at a path that ends with +name+, as Windows does while
  # another program has the file open, until a build pauses. Ruby can't undo a
  # prepend, so #let_go ends its effect.
  class Refusal < Module
    def initialize(name)
      super()
      @taken = true
      shape = self
      define_method(:rename) { |from, to| (shape.taken? && to.end_with?(name)) ? raise(Errno::EACCES, to) : super(from, to) }
    end

    def taken? = @taken

    def let_go = @taken = false

    def sleep(_seconds) = let_go
  end

  # Another program that keeps what it has, however long a build pauses.
  Keeper = Data.define(:pauses) do
    def sleep(seconds) = pauses << seconds
  end

  def setup
    @parent = Dir.mktmpdir("rdoculous-taken-file-test-")
    @path = File.join(@parent, "public")
    @program = Program.new
  end

  def teardown
    @refusal&.let_go
    @program.sleep(0)
    FileUtils.rm_rf(@parent)
  end

  # Only Windows refuses to move or replace an open file, so on another system
  # the tests with a Program pass whether a build pauses or not.
  def test_replaces_a_file_that_another_program_has_open_for_a_moment
    write({ "index.html" => "Old." })
    @program.open(File.join(@path, "index.html"))
    write({ "index.html" => "New." }, patience: pausing(@program))

    assert_equal "New.", read("index.html")
  end

  def test_puts_a_folder_in_place_when_another_program_has_a_file_in_it_open_for_a_moment
    write({ "libraries/chart.js" => "New." }, patience: pausing(@program)) { @program.open(File.join(it, "libraries/chart.js")) }

    assert_equal "New.", read("libraries/chart.js")
  end

  def test_waits_until_a_file_is_free
    @refusal = refuse("trunk/index.html")
    write({ "trunk/index.html" => "New." }, patience: pausing(@refusal))

    assert_equal "New.", read("trunk/index.html")
  end

  def test_waits_until_it_can_write_the_file_that_rdoc_knows_the_folder_by
    write({ "index.html" => "Old." })
    record = File.join(@path, "created.rid")
    File.chmod(0o444, record)
    clock = Object.new
    clock.define_singleton_method(:sleep) { |_| File.chmod(0o644, record) }
    write({ "index.html" => "New." }, patience: pausing(clock))

    assert_equal "New.", read("index.html")
  end

  def test_says_which_file_stays_taken_and_what_to_do_on_windows
    @refusal = refuse("trunk/index.html")
    keeper = Keeper.new([])
    error = assert_raises(RDoculous::Error) { write({ "trunk/index.html" => "New." }, patience: RDoculous::Patience.on(windows: true).with(clock: keeper)) }

    assert_equal "#{@path}/trunk/index.html: couldn't put the site in place: Permission denied. If another program has the file open, such as a web server, close the program, and build again.", error.message
    assert_in_delta 10, keeper.pauses.sum
  end

  def test_says_which_file_it_couldn_t_put_in_place_on_another_system
    @refusal = refuse("trunk/index.html")
    error = assert_raises(RDoculous::Error) { write({ "trunk/index.html" => "New." }, patience: RDoculous::Patience.on(windows: false)) }

    assert_equal "#{@path}/trunk/index.html: couldn't put the site in place: Permission denied", error.message
  end

  def test_puts_the_whole_site_in_place_in_the_build_after_one_that_a_taken_file_stopped
    pages = %w[index.html latest/index.html libraries/chart.js trunk/docs/guide_md.html trunk/index.html]
    write(pages.to_h { [it, "Old."] })
    @refusal = refuse("libraries/chart.js")
    assert_raises(RDoculous::Error) { write(pages.to_h { [it, "New."] }, patience: pausing(Keeper.new([]))) }
    @refusal.let_go
    write(pages.to_h { [it, "Newer."] })

    assert_equal(["Newer."], pages.map { read(it) }.uniq)
    assert_equal %w[public], Dir.children(@parent)
  end

  def test_moves_docs_that_were_set_aside_when_another_program_has_a_file_of_them_open_for_a_moment
    aside, site = %w[aside site].map { File.join(@parent, it).tap { |folder| Dir.mkdir(folder) } }
    write_file(aside, "v1.2/index.html", "New.")
    @program.open(File.join(aside, "v1.2/index.html"))
    closing = Thread.new { sleep(0.05).then { @program.sleep(0) } }
    RDoculous::Site::SetAside.new(folder: RDoculous::SiteFolder.new(["v1.2"]), notes: nil, aside:).write(site)
    closing.join

    assert_equal "New.", File.read(File.join(site, "v1.2/index.html"))
  end

  private def pausing(clock) = RDoculous::Patience.new(pauses: [1], clock:)

  private def write(files, patience: RDoculous::NoPatience::NONE)
    RDoculous::OutputFolder.new(@path, patience:).write do |stage|
      files.each { |path, text| write_file(stage, path, text) }
      yield stage if block_given?
    end
  end

  private def write_file(folder, path, text)
    FileUtils.mkdir_p(File.dirname(File.join(folder, path)))
    File.write(File.join(folder, path), text)
  end

  private def read(path) = File.read(File.join(@path, path))

  private def refuse(name) = Refusal.new(name).tap { File.singleton_class.prepend(it) }
end
