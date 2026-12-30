# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module SettingPlaces
    module OfAProject
      def self.faults(document) = (SettingsIn.new(document:).named("gems").any? ? OF_ONE_GEM : LIST).faults(document)
    end
  end
end
