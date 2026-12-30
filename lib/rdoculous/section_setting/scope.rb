# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SectionSetting
    class Scope < Data.define(:setting, :around)
      def mode = setting.properties.text("mode") || around.mode

      def pattern = setting.properties.text("path")&.then { around.pattern(it) }

      def folders = pattern&.stem&.folders || []

      def inside = Around.new(mode:, folders:)
    end
  end
end
