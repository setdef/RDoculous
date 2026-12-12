# frozen_string_literal: true

module RDoculous
  class Settings < Data.define(:name, :check_links, :style_sheet, :main_page, :examples, :excluded)
    def self.of(document) = new(name: string(document, "name"), check_links: check_links(document), style_sheet: string(document, "style-sheet"), main_page: string(document, "main-page"), examples: examples(document), excluded: patterns(document, "exclude"))

    def self.check_links(document) = document.get_arg("check-links")&.as_bool || false

    def self.examples(document) = document.get("examples")&.then { ExampleSettings.of(it) } || ExampleSettings::DEFAULT

    def self.string(document, name) = document.get_arg(name)&.as_string

    def self.patterns(document, name) = Setting.by_name(document).fetch(name, []).flat_map { PathPattern.all(it) }

    DEFAULT = new(name: nil, check_links: false, style_sheet: nil, main_page: nil, examples: ExampleSettings::DEFAULT, excluded: [])

    def check_links? = check_links
  end
end
