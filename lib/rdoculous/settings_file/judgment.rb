# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Judgment < Data.define(:text, :places)
      VALUE_CHECKS = [Call, *TextCheck::ALL].freeze

      # A value of the wrong shape can't be read, so nothing more is said of it.
      def complaints = readable? ? wrong_values : misshapen

      def readable? = misshapen.empty?

      def misshapen
        lines(Schema::SETTINGS)
      rescue Error => error
        error.message.lines(chomp: true)
      end

      def wrong_values = [places, *VALUE_CHECKS].flat_map { lines(it) }

      private def lines(check) = text.lines(check.faults(text.document))
    end
  end
end
