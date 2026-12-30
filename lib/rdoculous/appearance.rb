# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Appearance < Data.define(:theme, :style_sheet, :version_index)
    DEFAULT = new(theme: Theme, style_sheet: nil, version_index: nil)

    def self.in(layers) = new(theme: Themes::NAMED.fetch(layers.string("theme") || "aliki"), style_sheet: layers.file("style-sheet"), version_index: layers.file("version-index"))

    def style(folder) = Theme::Style.new(theme:, sheets: style_sheet&.copy(folder).to_a)

    def index_template = version_index&.template || IndexTemplate::DEFAULT
  end
end
