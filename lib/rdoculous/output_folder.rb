# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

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
      # A signal during the move would leave a mix of the old site and the new.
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

    private def merge(from, into) = Dir.each_child(from) { place(File.join(from, it), File.join(into, it)) }

    private def place(source, target) = folders?(source, target) ? merge(source, target) : File.rename(source, target)

    private def folders?(*paths)
      # A link can lead out of the output folder.
      paths.all? { File.directory?(it) && !File.symlink?(it) }
    end
  end
end
