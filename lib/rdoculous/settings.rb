# frozen_string_literal: true

module RDoculous
  class Settings < Data.define(:name, :check_links, :style, :version_index, :main_page, :excluded, :sidebar, :root, :lineup, :oldest_version, :canonical_root)
    def self.of(document) = SettingsDocument.new(document).settings

    DEFAULT = new(name: nil, check_links: true, style: Theme::Style::DEFAULT, version_index: nil, main_page: MainPage::DEFAULT, excluded: [], sidebar: Sidebar::DEFAULT, root: Root::NAMED.fetch("index"), lineup: Lineup::NAMED.fetch("minor"), oldest_version: NoOldestVersion::NONE, canonical_root: NoCanonicalRoot::NONE)

    def check_links? = check_links

    def selection = lineup.selection(oldest_version)
  end
end
