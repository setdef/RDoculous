# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Appearance < Data.define(:theme, :style_sheet, :version_index)
    def self.in(layers) = new(theme: Themes::NAMED.fetch(layers.string("theme") || "aliki"), style_sheet: layers.file("style-sheet"), version_index: layers.file("version-index"))

    def style(folder) = styled(style_sheet&.copy(folder))

    def flat_style(folder) = styled(style_sheet&.copy_flat(folder))

    def index_template = version_index&.template || IndexTemplate::DEFAULT

    private def styled(sheets) = Theme::Style.new(theme:, sheets: sheets.to_a)
  end
end
