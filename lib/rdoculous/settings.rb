# frozen_string_literal: true

module RDoculous
  class Settings < Data.define(:name, :check_links, :style_sheet, :version_index, :main_page, :excluded, :sidebar, :root)
    def self.of(document) = SettingsDocument.new(document).settings

    DEFAULT = new(name: nil, check_links: true, style_sheet: nil, version_index: nil, main_page: nil, excluded: [], sidebar: Sidebar::DEFAULT, root: Root::NAMED.fetch("index"))

    def check_links? = check_links
  end
end
