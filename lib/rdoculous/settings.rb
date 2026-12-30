# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Settings < Data.define(:name, :check_links, :theme, :style_sheet, :version_index, :main_page, :excluded, :sidebar, :root, :lineup, :tags, :oldest_version, :canonical_root)
    def self.of(layers) = SettingsDocument.new(layers).settings

    DEFAULT = new(name: nil, check_links: true, theme: Theme, style_sheet: nil, version_index: nil, main_page: MainPage::DEFAULT, excluded: [], sidebar: Sidebar::DEFAULT, root: Root::NAMED.fetch("index"), lineup: Lineup::NAMED.fetch("minor"), tags: ReleaseTags::DEFAULT, oldest_version: NoOldestVersion::NONE, canonical_root: NoCanonicalRoot::NONE)

    def check_links? = check_links

    def style(folder) = Theme::Style.new(theme:, sheets: style_sheet&.copy(folder).to_a)

    def index_template = version_index&.template || IndexTemplate::DEFAULT

    def sources = Sources.new(main_page:, excluded:, sections: sidebar.sections)

    def selection = lineup.selection(tags, oldest_version)
  end
end
