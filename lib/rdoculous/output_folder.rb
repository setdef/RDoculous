# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class OutputFolder
    def initialize(path, patience: Patience::HERE)
      @path = File.expand_path(path)
      @patience = patience
      @place = OutputPath.new(path: @path, patience:)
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
      changes = NameChanges.of(stage, @path)
      # A signal during the move would leave a mix of the old site and the new.
      Thread.handle_interrupt(SignalException => :never) { publish(stage, started) }
      OldNames.new(changes: changes.make(@patience))
    end

    private def publish(stage, started)
      Move.new(from: stage, into: @place).run
      @place.with(path: @rdoc.record).put { @rdoc.mark(started) }
    end
  end
end
