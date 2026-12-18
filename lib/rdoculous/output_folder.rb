# frozen_string_literal: true

require "fileutils"
require "tmpdir"

module RDoculous
  class OutputFolder
    def initialize(path)
      @path = File.expand_path(path)
      @rdoc = RDocFolder.new(@path)
    end

    def to_s = @path

    def write(&)
      started = Time.now
      @rdoc.admit
      # Not Dir.mktmpdir's block form, which raised on Ruby 4.0.10 when its
      # folder was gone at the end of the block. Ruby 4.1.0-preview2 doesn't
      # raise (checked 2026-12-13).
      fill(Dir.mktmpdir(".rdoculous-", File.dirname(@path)), started, &)
    end

    private def fill(stage, started)
      yield stage
      # A signal while the site moves in would leave part of the old site
      # and part of the new.
      Thread.handle_interrupt(SignalException => :never) do
        move(stage)
        @rdoc.mark(started)
      end
    ensure
      FileUtils.rm_rf(stage)
    end

    private def move(stage)
      merge(stage, @path)
    rescue SystemCallError => error
      raise Error, "#{@path}: couldn't put the site in place: #{error.message}"
    end

    # Moved, not copied, so that a reader never finds a page half written:
    # a folder the output folder lacks moves whole, and a file replaces the
    # one of the same name. RDoc writes into an output folder that way too,
    # and leaves the rest.
    private def merge(from, into) = Dir.each_child(from) { place(File.join(from, it), File.join(into, it)) }

    private def place(source, target) = folders?(source, target) ? merge(source, target) : File.rename(source, target)

    # A link is never a folder here, so the site never reaches through one
    # to a folder outside the output folder.
    private def folders?(*paths) = paths.all? { File.directory?(it) && !File.symlink?(it) }
  end
end
