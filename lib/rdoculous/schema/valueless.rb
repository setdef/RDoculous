# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Valueless < Data.define(:name)
      def faults(setting) = setting.arguments.entries.map { Fault.at(it, "#{name} can't have an argument") }
    end
  end
end
