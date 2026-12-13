# frozen_string_literal: true

module RDoculous
  class Settings < Data.define(:name, :check_links, :style_sheet, :version_index, :main_page, :examples, :excluded, :sidebar)
    def self.of(document) = SettingsDocument.new(document).settings

    DEFAULT = new(name: nil, check_links: false, style_sheet: nil, version_index: nil, main_page: nil, examples: ExampleSettings::DEFAULT, excluded: [], sidebar: Sidebar::DEFAULT)

    def check_links? = check_links
  end
end
