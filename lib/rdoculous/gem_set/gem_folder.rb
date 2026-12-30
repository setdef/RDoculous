# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class GemFolder < Data.define(:path)
      def name = File.basename(path)

      def settings_file(checkout) = SettingsFile.in(checkout, name: File.join(path, SettingsFile::PATH), places: SettingPlaces::OF_THE_SET)

      def site(stage) = GemSite.new(path: File.join(stage, name))

      def of(complaint) = "#{complaint} in #{path}"
    end
  end
end
