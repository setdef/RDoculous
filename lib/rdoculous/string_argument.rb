# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class StringArgument < Data.define(:call)
    def line = text.split.join(" ")

    private def text = strings.join.scrub

    private def strings = call.arguments.arguments.map(&:unescaped)
  end
end
