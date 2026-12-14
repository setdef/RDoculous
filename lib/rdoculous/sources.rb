# frozen_string_literal: true

module RDoculous
  class Sources < Data.define(:main_page, :excluded, :sections)
    GUIDES = "{doc,docs}/**/*.{md,rdoc}"

    REFERENCE = "{lib/**/*.rb,sig/**/*.rbs}"

    PAGES = "**/*.{md,rdoc}"

    PATTERNS = ["{README,README.*}", "*.{md,rdoc}", GUIDES, REFERENCE, Examples::PATTERN].freeze

    def initialize(main_page:, excluded: [], sections: Sections::DEFAULT) = super

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.page?(path) = Glob.match?(PAGES, path)

    def self.reference?(path) = Glob.match?(REFERENCE, path) && !Examples.signature?(path)

    def include?(path) = selected?(path) && !excludes?(path)

    def excludes?(path) = excluded.any? { it.covers?(path) }

    private def selected?(path) = documented?(path) || main_page.selects?(path) || sections.selects?(path)

    private def documented?(path) = PATTERNS.any? { Glob.match?(it, path) } && !Examples.signature?(path)
  end
end
