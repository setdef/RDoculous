# frozen_string_literal: true

module RDoculous
  class Sources < Data.define(:main_page, :excluded)
    GUIDES = "{doc,docs}/**/*.{md,rdoc}"

    PATTERNS = ["{README,README.*}", "*.md", GUIDES, "lib/**/*.rb", "sig/**/*.rbs", Examples::PATTERN].freeze

    def initialize(main_page:, excluded: []) = super

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.guide?(path) = Glob.match?(GUIDES, path)

    def include?(path) = (documented?(path) || main_page.selects?(path)) && !excludes?(path)

    def excludes?(path) = excluded.any? { it.covers?(path) }

    private def documented?(path) = PATTERNS.any? { Glob.match?(it, path) } && !Examples.signature?(path)
  end
end
