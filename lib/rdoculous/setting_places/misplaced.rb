# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module SettingPlaces
    class Misplaced < Data.define(:names, :message)
      def faults(document) = SettingsIn.new(document:).named(*names).map { fault(it) }

      private def fault(setting) = Fault.at(setting, format(message, setting.name))
    end
  end
end
