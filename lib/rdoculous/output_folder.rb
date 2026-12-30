# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class OutputFolder
    def initialize(path) = @path = File.expand_path(path)

    def to_s = @path

    def write(&)
      started = Time.now
      RDocFolder.new(@path).admit
      Dir.mktmpdir(".rdoculous-", File.dirname(@path)) { fill(it, started, &) }
    end

    private def fill(stage, started)
      made = yield stage
      RDocFolder.new(stage).mark(started)
      publish(stage)
      made
    end

    private def publish(stage)
      # A signal during the move would leave a mix of the old site and the new.
      Thread.handle_interrupt(SignalException => :never) { Move.new(from: stage, into: OutputPath.at(@path)).run }
    end
  end
end
