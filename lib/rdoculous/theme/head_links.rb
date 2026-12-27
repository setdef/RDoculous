# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class HeadLinks < Data.define(:scheme_scripts, :style_sheets)
      ALIKI_STYLE_SHEET = "css/rdoc.css"

      ALIKI_SCHEME_SCRIPT = "js/theme-toggle.js"

      # Aliki's style sheets have their dark colors under data-theme="dark", and
      # so does a project's, so only Aliki's script makes a page dark.
      def self.of_aliki(docs) = new(scheme_scripts: [docs.join(ALIKI_SCHEME_SCRIPT)], style_sheets: [ALIKI_STYLE_SHEET, File.basename(STYLESHEET)].map { docs.join(it) })

      def with_sheets(sheets) = with(style_sheets: style_sheets + sheets)
    end
  end
end
