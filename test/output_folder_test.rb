# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require_relative "test_helper"

class OutputFolderTest < Minitest::Test
  def setup
    @parent = Dir.mktmpdir("rdoculous-output-folder-test-")
    @path = File.join(@parent, "public")
    @signals = []
    @state = Dir.mktmpdir("rdoculous-output-folder-state-")
    @built_sites = RDoculous::BuiltSites.in(@state)
  end

  def teardown
    @signals.each(&:disarm)
    FileUtils.rm_rf([@parent, @state])
  end

  def test_puts_what_the_block_wrote_in_its_place_and_leaves_nothing_beside_it
    RDoculous::OutputFolder.new(@path, @built_sites).replace { File.write(File.join(it, "index.html"), "The site.") }

    assert_equal "The site.", File.read(File.join(@path, "index.html"))
    assert_equal %w[public], Dir.children(@parent)
  end

  def test_leaves_nothing_beside_it_when_the_block_raises
    assert_raises(RDoculous::Error) { RDoculous::OutputFolder.new(@path, @built_sites).replace { raise RDoculous::Error, "RDoc failed" } }

    assert_empty Dir.children(@parent)
  end

  def test_records_the_site_it_put_in_place
    RDoculous::OutputFolder.new(@path, @built_sites).replace { File.write(File.join(it, "index.html"), "The site.") }

    assert @built_sites.built?(@path)
  end

  def test_says_it_left_the_site_unrecorded_when_it_can_t_write_the_record
    File.write(File.join(@state, "file"), "")
    unwritable = RDoculous::BuiltSites.in(File.join(@state, "file"))
    error = assert_raises(RDoculous::Error) { RDoculous::OutputFolder.new(@path, unwritable).replace { File.write(File.join(it, "index.html"), "New.") } }

    assert_equal "New.", File.read(File.join(@path, "index.html"))
    assert_match(/\Awrote the site to #{Regexp.escape(@path)}, but couldn't record it, so the next build refuses it: /, error.message)
  end

  def test_replaces_a_folder_that_an_older_rdoculous_marked_and_leaves_out_the_mark
    Dir.mkdir(@path)
    File.write(File.join(@path, ".rdoculous-site"), "RDoculous wrote this folder, and replaces all of it on its next build.\n")
    RDoculous::OutputFolder.new(@path, @built_sites).replace { File.write(File.join(it, "index.html"), "New.") }

    assert_equal %w[index.html], Dir.children(@path)
  end

  # A signal reaches the main thread at any instant. This makes it arrive just
  # before the +nth+ call of +method+, so the test picks the instant instead of
  # racing for it. A prepended module stays, so +disarm+ ends its effect.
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

  SIGNALS = { ctrl_c: [Interrupt, []], sigterm: [SignalException, ["TERM"]] }.freeze
  STEPS = {
    the_old_site_moves_aside: [File.singleton_class, :rename, 1],
    the_new_site_moves_into_place: [File.singleton_class, :rename, 2],
    the_old_site_is_deleted: [FileUtils.singleton_class, :rm_rf, 1],
  }.freeze

  SIGNALS.each do |name, (signal, message)|
    STEPS.each do |step, (owner, method, nth)|
      define_method(:"test_leaves_a_whole_site_when_#{name}_arrives_before_#{step}") do
        RDoculous::OutputFolder.new(@path, @built_sites).replace { File.write(File.join(it, "index.html"), "Old.") }
        @signals << Signal.new(method, nth, signal, message)
        owner.prepend(@signals.last)
        RDoculous::OutputFolder.new(@path, @built_sites).replace { File.write(File.join(it, "index.html"), "New.") }
      rescue signal
        assert_includes %w[Old. New.], File.read(File.join(@path, "index.html"))
        assert_equal %w[public], Dir.children(@parent)
      else
        flunk "#{name} didn't arrive"
      end
    end
  end
end
