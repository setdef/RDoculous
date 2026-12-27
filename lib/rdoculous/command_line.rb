# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CommandLine
    STOPPED = 130

    def initialize(out:, err:, folder:)
      @out = out
      @err = err
      @folder = folder
    end

    def run(arguments)
      return help(arguments) if Help.asked?(arguments)

      act(Request.parse(arguments))
    rescue Error => error
      error.report_to(@err)
    end

    private def help(arguments) = say(Help.page(arguments.first, long: true))

    private def act(request)
      return build(request) if request.build?
      return say("rdoculous #{VERSION}") if request.version?

      usage
    end

    private def build(request)
      Build.new(request:, folder: @folder, console: Console.new(out: @out, err: @err)).run
      0
    rescue Interrupt
      stopped
    end

    private def say(text)
      @out.puts(text)
      0
    end

    private def stopped
      @err.puts "rdoculous: build stopped"
      STOPPED
    end

    private def usage
      @err.puts(Help.overview(long: false))
      2
    end
  end
end
