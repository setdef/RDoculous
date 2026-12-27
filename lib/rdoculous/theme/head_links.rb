# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class HeadLinks < Data.define(:style_sheets)
      ALIKI_STYLE_SHEET = "css/rdoc.css"

      def self.of_aliki(docs) = new(style_sheets: [ALIKI_STYLE_SHEET, File.basename(STYLESHEET)].map { docs.join(it) })

      def with_sheets(sheets) = with(style_sheets: style_sheets + sheets)
    end
  end
end
