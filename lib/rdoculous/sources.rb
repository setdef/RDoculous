# frozen_string_literal: true

module RDoculous
  module Sources
    PATTERNS = ["{README,README.*}", "*.md", "{doc,docs}/**/*.{md,rdoc}", "lib/**/*.rb", "sig/**/*.rbs", Examples::PATTERN].freeze

    MAIN_PAGES = %w[README.md README.markdown README.rdoc README.txt README].freeze

    def self.include?(path) = PATTERNS.any? { Glob.match?(it, path) } && !Examples.signature?(path)

    def self.main_page(paths) = MAIN_PAGES.find { paths.include?(it) }
  end
end
