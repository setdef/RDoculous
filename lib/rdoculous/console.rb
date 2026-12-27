# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Console < Data.define(:out, :err)
    def say(message) = err.puts("rdoculous: #{message}")

    def show(text)
      out.puts(text)
      # Into a pipe or a file, Ruby would write this after everything that a
      # build says.
      out.flush
    end
  end
end
