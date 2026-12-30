# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Value
      def self.of(rule, name:) = rule ? new(rule, name:) : Valueless.new(name)

      def initialize(rule, name:)
        @count = Count.of(rule, name:)
        @validation = Validation.of(rule)
      end

      def faults(setting) = [*@count.faults(setting), *setting.arguments.entries.flat_map { @validation.faults(setting.name, it) }]
    end
  end
end
