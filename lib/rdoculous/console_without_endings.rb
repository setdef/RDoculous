# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ConsoleWithoutEndings < Data.define(:console)
    def say(message) = console.say(message)

    def end_with(_text) = nil

    def finish = nil
  end
end
