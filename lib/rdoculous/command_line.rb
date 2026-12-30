# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CommandLine
    STOPPED = 130

    COMMANDS = { "build" => BuildCommand, "build-gem" => WorkCommand }.freeze

    def initialize(out:, err:, folder:, input: $stdin)
      @streams = Streams.new(out:, err:, input:)
      @folder = folder
    end

    def run(arguments)
      Help.asked?(arguments) ? help(arguments) : act(Request.parse(arguments))
    rescue Error => error
      error.report_to(@streams.err)
    end

    private def help(arguments) = @streams.say(Help.page(arguments.first, long: true))

    private def act(request) = COMMANDS.fetch(request.command, NoCommand).new(request:, folder: @folder, streams: @streams).run
  end
end
