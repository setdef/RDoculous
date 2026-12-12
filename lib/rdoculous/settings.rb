# frozen_string_literal: true

module RDoculous
  class Settings < Data.define(:name, :check_links, :style_sheet)
    def self.of(document) = new(name: string(document, "name"), check_links: document.get_arg("check-links")&.as_bool || false, style_sheet: string(document, "style-sheet"))

    def self.string(document, name) = document.get_arg(name)&.as_string

    DEFAULT = new(name: nil, check_links: false, style_sheet: nil)

    def check_links? = check_links
  end
end
