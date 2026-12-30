# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Alone < Data.define(:file)
      def settings
        Error.stop(mistakes)
        Settings.of(layers)
      end

      def mistakes = judgment.readable? ? mistakes_in_values : judgment.misshapen

      private def mistakes_in_values = SumOfLayers.new(layers:).mistakes(judgment.wrong_values)

      private def judgment = file.judgment

      private def layers = SettingsLayers.new(all: [file.layer])
    end
  end
end
