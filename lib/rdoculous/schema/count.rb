# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Count < Data.define(:name, :min, :limit)
      def self.of(rule, name:) = new(name:, min: rule.number("min"), limit: Limit.of(rule))

      def faults(setting) = [too_few(setting), *too_many(setting)].compact

      private def too_many(setting) = limit.faults(setting.arguments.entries) { takes("at most", it) }

      private def too_few(setting) = (Fault.at(setting, takes("at least", min)) if short?(setting))

      private def short?(setting) = setting.arguments.entries.size < min

      private def takes(bound, number) = "#{name} takes #{bound} #{number} argument#{'s' unless number == 1}"
    end
  end
end
