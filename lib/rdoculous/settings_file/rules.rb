# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    module Rules
      VALUE_CHECKS = [*TextCheck::ALL, Call].freeze

      def self.faults(document)
        # The checks beyond the schema read values that a file of the wrong shape
        # can lack.
        Schema::SETTINGS.faults(document).then { it.empty? ? of_values(document) : it }
      end

      def self.of_values(document) = VALUE_CHECKS.flat_map { it.faults(document) }

      private_class_method :of_values
    end
  end
end
