# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class OwnFiles < Data.define(:theme)
      def folder = SiteFolder::ROOT

      def write(site) = Copy.new(site).write(files.transform_values { File.binread(it) })

      # Only the default theme's list needs Aliki's style sheet, and one folder of a
      # set can spare it.
      private def files = { Theme::HeadLinks::ALIKI_STYLE_SHEET => Theme::HeadLinks.aliki_style_sheet, **named }

      private def named = [*theme.style_sheets, *theme.version_files].to_h { [File.basename(it), it] }
    end
  end
end
