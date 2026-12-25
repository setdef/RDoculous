# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Limit < Data.define(:max)
      def self.of(rule) = new(max: rule.optional("max")&.integer)

      def faults(items)
        return [] unless (most = max) && (past = items[most])

        [Fault.at(past, yield(most))]
      end
    end
  end
end
