# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require_relative "../test_helper"

class OutputFolderTest < Minitest::Test
  def setup
    @parent = Dir.mktmpdir("rdoculous-output-folder-test-")
    @path = File.join(@parent, "public")
    @prepended = []
    # RDoc writes this time into created.rid in place of the one it's given.
    @epoch = ENV.delete("SOURCE_DATE_EPOCH")
  end

  def teardown
    @prepended.each(&:disarm)
    FileUtils.rm_rf(@parent)
    ENV["SOURCE_DATE_EPOCH"] = @epoch
  end

  def test_makes_a_missing_folder_and_puts_what_the_block_wrote_in_it_and_nothing_beside_it
    write("The site.")

    assert_equal "The site.", File.read(File.join(@path, "index.html"))
    assert_equal %w[public], Dir.children(@parent)
  end

  def test_writes_again_into_a_folder_it_wrote
    write("Old.")
    write("New.")

    assert_equal "New.", File.read(File.join(@path, "index.html"))
  end

  def test_leaves_the_files_it_didn_t_write_in_a_folder_it_writes_into
    write("Old.")
    File.write(File.join(@path, "CNAME"), "docs.example.com")
    write("New.")

    assert_equal "docs.example.com", File.read(File.join(@path, "CNAME"))
  end

  def test_replaces_a_file_inside_a_folder_and_leaves_the_folder_s_other_files
    RDoculous::OutputFolder.new(@path).write { write_file(it, "trunk/old.html", "Old.") }
    RDoculous::OutputFolder.new(@path).write { write_file(it, "trunk/index.html", "New.") }

    assert_equal %w[index.html old.html], Dir.children(File.join(@path, "trunk")).sort
  end

  def test_puts_an_empty_folder_in_place
    RDoculous::OutputFolder.new(@path).write { FileUtils.mkdir_p(File.join(it, "docs/images")) }

    assert_empty Dir.children(File.join(@path, "docs/images"))
  end

  def test_makes_folders_with_the_permissions_that_a_folder_has_here
    Dir.mkdir(File.join(@parent, "any"))
    RDoculous::OutputFolder.new(@path).write { write_file(it, "docs/images/cart.svg", "New.") }

    assert_equal [File.stat(File.join(@parent, "any")).mode], %w[docs docs/images].map { File.stat(File.join(@path, it)).mode }.uniq
  end

  def test_refuses_an_empty_folder_as_rdoc_does
    Dir.mkdir(@path)
    error = assert_raises(RDoculous::Error) { write("New.") }

    assert_equal "Directory #{@path} already exists, but it looks like it isn't an RDoc directory. Name another folder with --output.", error.message
    assert_empty Dir.children(@path)
  end

  def test_refuses_a_folder_of_someone_else_s_files_and_leaves_them
    Dir.mkdir(@path)
    File.write(File.join(@path, "keep.txt"), "mine")

    assert_raises(RDoculous::Error) { write("New.") }
    assert_equal %w[keep.txt], Dir.children(@path)
  end

  def test_refuses_a_file
    File.write(@path, "mine")
    error = assert_raises(RDoculous::Error) { write("New.") }

    assert_equal "#{@path} exists and is not a directory. Name another folder with --output.", error.message
    assert_equal "mine", File.read(@path)
  end

  def test_writes_into_a_folder_that_rdoc_wrote
    rdoc(@path)
    write("New.")

    assert_equal "New.", File.read(File.join(@path, "index.html"))
  end

  def test_leaves_a_folder_rdoc_writes_into
    write("Old.")
    rdoc(@path)

    assert_path_exists File.join(@path, "Cart.html")
  end

  def test_writes_into_created_rid_the_time_the_build_started_so_rdoc_takes_the_folder_without_force_update
    started = Time.utc(2026, 1, 2, 3, 4, 5)
    clock = Clock.new(started)
    @prepended << clock
    Time.singleton_class.prepend(clock)
    RDoculous::OutputFolder.new(@path).write { clock.time = started + 60 }
    clock.disarm

    assert_equal started, Time.rfc2822(File.foreach(File.join(@path, "created.rid")).first.to_s.chomp)
    rdoc(@path, "--no-force-update")

    assert_path_exists File.join(@path, "Cart.html")
  end

  def test_leaves_the_folder_as_it_was_and_nothing_beside_it_when_the_block_raises
    write("Old.")

    assert_raises(RDoculous::Error) { RDoculous::OutputFolder.new(@path).write { raise RDoculous::Error, "RDoc failed" } }
    assert_equal "Old.", File.read(File.join(@path, "index.html"))
    assert_equal %w[public], Dir.children(@parent)
  end

  def test_writes_into_the_folder_after_a_build_that_ctrl_c_stopped
    write("Old.")
    assert_raises(Interrupt) { RDoculous::OutputFolder.new(@path).write { raise Interrupt } }
    write("New.")

    assert_equal "New.", File.read(File.join(@path, "index.html"))
  end

  def test_writes_into_the_folder_after_a_first_build_that_ctrl_c_stopped
    assert_raises(Interrupt) { RDoculous::OutputFolder.new(@path).write { raise Interrupt } }
    write("New.")

    assert_equal "New.", File.read(File.join(@path, "index.html"))
  end

  def test_says_what_it_couldn_t_put_in_place
    write("Old.")
    File.write(File.join(@path, "docs"), "mine")
    error = assert_raises(RDoculous::Error) { RDoculous::OutputFolder.new(@path).write { write_file(it, "docs/guide.html", "New.") } }

    assert_equal "#{@path}/docs: couldn't put the site in place: File exists", error.message
  end

  def test_says_which_page_has_a_folder_in_its_place
    RDoculous::OutputFolder.new(@path).write { FileUtils.mkdir_p(File.join(it, "docs/guide.html")) }
    error = assert_raises(RDoculous::Error) { RDoculous::OutputFolder.new(@path).write { write_file(it, "docs/guide.html", "New.") } }

    assert_equal "#{@path}/docs/guide.html: couldn't put the site in place: Is a directory", error.message
    assert_empty Dir.children(File.join(@path, "docs/guide.html"))
  end

  def test_writes_through_a_link_to_a_folder_as_rdoc_does
    elsewhere = File.join(@parent, "elsewhere")
    Dir.mkdir(elsewhere)
    write("Old.")
    File.symlink(elsewhere, File.join(@path, "trunk"))
    RDoculous::OutputFolder.new(@path).write { write_file(it, "trunk/index.html", "New.") }

    assert_equal "New.", File.read(File.join(elsewhere, "index.html"))
  end

  def test_replaces_a_link_to_a_file_and_leaves_the_file
    write("Old.")
    File.symlink(File.join(@path, "index.html"), File.join(@path, "start.html"))
    RDoculous::OutputFolder.new(@path).write { write_file(it, "start.html", "New.") }

    assert_equal ["Old.", "New."], %w[index.html start.html].map { File.read(File.join(@path, it)) }
  end

  # Raises a signal's exception just before the +nth+ call of +method+, so that
  # the test doesn't race for that instant. Ruby can't undo a prepend, so
  # #disarm ends its effect.
  class Signal < Module
    def initialize(method, nth, signal, message)
      super()
      @armed = true
      calls = 0
      shape = self
      define_method(method) do |*arguments|
        calls += 1
        Thread.current.raise(signal.new(*message)) if calls == nth && shape.armed?
        super(*arguments)
      end
    end

    def armed? = @armed

    def disarm = @armed = false
  end

  class Clock < Module
    attr_accessor :time

    def initialize(time)
      super()
      @armed = true
      @time = time
      shape = self
      define_method(:now) { |**options| shape.armed? ? shape.time : super(**options) }
    end

    def armed? = @armed

    def disarm = @armed = false
  end

  SIGNALS = { ctrl_c: [Interrupt, []], sigterm: [SignalException, ["TERM"]] }.freeze
  STEPS = {
    the_first_file_moves_into_place: [File.singleton_class, :rename, 1],
    the_second_file_moves_into_place: [File.singleton_class, :rename, 2],
  }.freeze

  SIGNALS.each do |name, (signal, message)|
    STEPS.each do |step, (owner, method, nth)|
      define_method(:"test_puts_the_whole_site_in_place_when_#{name}_arrives_before_#{step}") do
        write("Old.")
        @prepended << Signal.new(method, nth, signal, message)
        owner.prepend(@prepended.last)
        RDoculous::OutputFolder.new(@path).write do
          write_file(it, "index.html", "New.")
          write_file(it, "trunk/index.html", "New.")
        end
      rescue signal
        assert_equal %w[New. New.], %w[index.html trunk/index.html].map { File.read(File.join(@path, it)) }
        assert_equal %w[public], Dir.children(@parent)
      else
        flunk "#{name} didn't arrive"
      end
    end
  end

  private def write(text) = RDoculous::OutputFolder.new(@path).write { write_file(it, "index.html", text) }

  private def write_file(folder, path, text)
    FileUtils.mkdir_p(File.dirname(File.join(folder, path)))
    File.write(File.join(folder, path), text)
  end

  # RDoculous prepends FlaglessOutput, which leaves out created.rid, to RDoc's
  # runner, so this calls the method under it.
  private def rdoc(folder, *flags) = Dir.mktmpdir do |project|
    File.write(File.join(project, "cart.rb"), "# A cart.\nclass Cart; end\n")
    document = RDoc::RDoc.instance_method(:document).super_method
    Dir.chdir(project) { document.bind_call(RDoc::RDoc.new, ["--quiet", *flags, "--output", folder, "cart.rb"]) }
  end
end
