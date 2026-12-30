# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Style < Data.define(:theme, :sheets)
      def files = theme.style_sheets + sheets

      def arguments = files.flat_map { ["--template-stylesheets", it] }

      def head_links(docs, shared) = theme.head_links(docs, shared).with_sheets(sheets.map { docs.copy_of(it) })

      DEFAULT = new(theme: Theme, sheets: [])
    end
  end
end
