# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class HeadLinks < Data.define(:scheme_scripts, :style_sheets)
      ALIKI_STYLE_SHEET = "css/rdoc.css"

      def self.aliki_style_sheet = File.join(RDoc::Options.new.template_dir_for("aliki").to_s, ALIKI_STYLE_SHEET)

      # Aliki's style sheets have their dark colors under data-theme="dark", and
      # so does a project's, so only a script makes the page dark.
      def self.of_aliki(docs) = new(scheme_scripts: [docs.copy_of(FRONT_SCHEME_SCRIPT)], style_sheets: [docs.join(ALIKI_STYLE_SHEET), docs.copy_of(STYLESHEET)])

      def with_sheets(sheets) = with(style_sheets: style_sheets + sheets)
    end
  end
end
