# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Settings < Data.define(:name, :check_links, :appearance, :main_page, :excluded, :sidebar, :root, :lineup, :tags, :oldest_version, :canonical_root)
    def self.of(layers) = SettingsDocument.new(layers).settings

    DEFAULT = new(name: nil, check_links: true, appearance: Appearance::DEFAULT, main_page: MainPage::DEFAULT, excluded: [], sidebar: Sidebar::DEFAULT, root: Root::NAMED.fetch("index"), lineup: Lineup::NAMED.fetch("minor"), tags: ReleaseTags::DEFAULT, oldest_version: NoOldestVersion::NONE, canonical_root: NoCanonicalRoot::NONE)

    def check_links? = check_links

    def sources = Sources.new(main_page:, excluded:, sections: sidebar.sections)

    def selection = lineup.selection(tags, oldest_version)
  end
end
