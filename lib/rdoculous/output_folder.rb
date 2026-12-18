# frozen_string_literal: true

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
      Dir.mktmpdir(".rdoculous-", File.dirname(@path)) { fill(it, started, &) }
    end

    private def fill(stage, started)
      yield stage
      # A signal while the site moves in would leave part of the old site
      # and part of the new.
      Thread.handle_interrupt(SignalException => :never) do
        move(stage)
        @rdoc.mark(started)
      end
    end

    private def move(stage)
      merge(stage, @path)
    rescue SystemCallError => error
      raise Error, "#{@path}: couldn't put the site in place: #{error.message}"
    end

    # Moved, not copied, so that a reader never finds a page half written:
    # a folder the output folder lacks moves whole, and a file replaces the
    # one of the same name. RDoc, too, replaces the files of the same name in
    # its output folder and leaves the rest, though it writes over each.
    private def merge(from, into) = Dir.each_child(from) { place(File.join(from, it), File.join(into, it)) }

    private def place(source, target) = folders?(source, target) ? merge(source, target) : File.rename(source, target)

    # A link is never a folder here, so the site never reaches through one
    # to a folder outside the output folder.
    private def folders?(*paths) = paths.all? { File.directory?(it) && !File.symlink?(it) }
  end
end
