# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Members < Data.define(:all)
      def themes = all.map { it.settings.appearance.theme }.uniq

      def jobs(stage, origin) = all.map { it.job(stage, origin) }.sort_by(&:order)

      def written = all.map(&:written)
    end
  end
end
