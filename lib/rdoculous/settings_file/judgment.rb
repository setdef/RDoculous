# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Judgment < Data.define(:text)
      VALUE_CHECKS = [Call, *TextCheck::ALL].freeze

      def misshapen
        lines(Schema::SETTINGS)
      rescue Error => error
        error.message.lines(chomp: true)
      end

      def wrong_values = VALUE_CHECKS.flat_map { lines(it) }

      private def lines(check) = text.lines(check.faults(text.document))
    end
  end
end
