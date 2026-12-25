# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Choices < Data.define(:values)
      def self.of(rule) = rule ? new(values: rule.words) : AnyChoice

      def faults(key, entry) = allows?(entry) ? [] : [Fault.at(entry, "#{key} takes #{values.join(' or ')}, not #{Type.written(entry)}")]

      private def allows?(entry) = values.include?(entry.value.as_string.to_s)
    end
  end
end
