# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require_relative "../test_helper"
require_relative "../support/refusal"

class TakenFileTest < Minitest::Test
  # Another program, which has files open until a build pauses.
  class Program
    def initialize = @files = []

    def open(path) = @files << File.open(path)

    def sleep(_seconds) = @files.each(&:close)
  end

  # A disk that has trunk/docs under the name Docs, which an earlier build gave
  # it.
  class OldName < Module
    def initialize
      super
      @there = true
      shape = self
      define_method(:of) { |site, folder| super(site, folder).then { shape.there? ? it.with(on_disk: shape) : it } }
    end

    def in_place_of(path) = ("trunk/Docs" if path == "trunk/docs")

    def there? = @there

    def let_go = @there = false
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
    [@refusal, @old_name].compact.each(&:let_go)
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

  def test_gives_a_folder_its_new_name_when_another_program_has_a_file_in_it_open_for_a_moment
    write({ "Docs/usage_md.html" => "Old." })
    @program.open(File.join(@path, "Docs/usage_md.html"))
    write({ "docs/usage_md.html" => "New." }, patience: pausing(@program))

    assert_includes Dir.children(@path), "docs"
    assert_equal "New.", read("docs/usage_md.html")
  end

  def test_goes_on_with_the_old_name_of_a_folder_that_another_program_keeps
    keeper = Keeper.new([])
    keep_an_old_name
    kept = write({ "index.html" => "New.", "trunk/docs/usage_md.html" => "New." }, patience: RDoculous::Patience.on(windows: true).with(clock: keeper))

    assert_equal [RDoculous::NameChange.new(folder: @path, old: "trunk/Docs", new: "trunk/docs")], kept.changes
    assert_equal %w[New. New.], [read("index.html"), read("trunk/docs/usage_md.html")]
    assert_in_delta 10, keeper.pauses.sum
  end

  def test_ends_the_wait_for_a_folder_s_name_at_ctrl_c
    keep_an_old_name
    person = Object.new
    person.define_singleton_method(:sleep) { |_| Thread.current.raise(Interrupt) }

    assert_raises(Interrupt) { write({ "trunk/docs/usage_md.html" => "New." }, patience: RDoculous::Patience.new(pauses: [1, 2], clock: person)) }
    assert_equal "New.", read("trunk/docs/usage_md.html")
  end

  def test_has_no_old_name_to_tell_of_in_a_new_folder = assert_empty write({ "docs/usage_md.html" => "New." }).changes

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

  private def keep_an_old_name
    @refusal = refuse("docs")
    @old_name = OldName.new.tap { RDoculous::NameChanges.singleton_class.prepend(it) }
  end

  private def refuse(name) = Refusal.of(name)
end
