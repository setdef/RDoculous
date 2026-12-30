# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Alone < Data.define(:file)
      def settings
        Error.stop(judgment.misshapen)
        Error.stop(mistakes)
        Settings.of(layers)
      end

      private def judgment = file.judgment

      private def mistakes = SumOfLayers.new(layers:).mistakes(judgment.wrong_values)

      private def layers = SettingsLayers.new(all: [file.layer])
    end
  end
end
