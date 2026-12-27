# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Console < Data.define(:err)
    def say(message) = err.puts("rdoculous: #{message}")
  end
end
