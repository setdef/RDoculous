# frozen_string_literal: true

module RDoculous
  class Sources < Data.define(:main_page, :excluded, :sections)
    GUIDES = "{doc,docs}/**/*.{md,rdoc}"

    REFERENCE = "{lib/**/*.rb,sig/**/*.rbs}"

    PAGES = "**/*.{md,rdoc}"

    PATTERNS = ["{README,README.*}", "*.md", GUIDES, REFERENCE, Examples::PATTERN].freeze

    def initialize(main_page:, excluded: [], sections: Sections::DEFAULT) = super

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.guide?(path) = Glob.match?(GUIDES, path)

    def self.paged_by_type?(path) = [REFERENCE, PAGES].any? { Glob.match?(it, path) }

    def include?(path) = selected?(path) && !excludes?(path)

    def excludes?(path) = excluded.any? { it.covers?(path) }

    private def selected?(path) = documented?(path) || main_page.selects?(path) || sections.lists_file?(path)

    private def documented?(path) = PATTERNS.any? { Glob.match?(it, path) } && !Examples.signature?(path)
  end
end
