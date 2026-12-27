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

      def copied = sheets.empty? ? self : with(sheets: yield(sheets))

      def head_links(docs) = theme.head_links(docs).with_sheets(sheets.map { docs.join(File.basename(it)) })

      DEFAULT = new(theme: Theme, sheets: [])
    end
  end
end
