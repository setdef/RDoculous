# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Console
    PREFIX = "rdoculous: "

    def initialize(out:, err:)
      @out = out
      @err = err
      @endings = []
    end

    def say(message) = @err.puts("#{PREFIX}#{message}")

    def end_with(text) = @endings << text

    def finish = @endings.each { @out.puts(it) }
  end
end
