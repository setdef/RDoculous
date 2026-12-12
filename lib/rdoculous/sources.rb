# frozen_string_literal: true

module RDoculous
  class Sources < Data.define(:main_page)
    GUIDES = "{doc,docs}/**/*.{md,rdoc}"

    PATTERNS = ["{README,README.*}", "*.md", GUIDES, "lib/**/*.rb", "sig/**/*.rbs", Examples::PATTERN].freeze

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.guide?(path) = Glob.match?(GUIDES, path)

    def include?(path) = documented?(path) || main_page.selects?(path)

    private def documented?(path) = PATTERNS.any? { Glob.match?(it, path) } && !Examples.signature?(path)
  end
end
