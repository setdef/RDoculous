# frozen_string_literal: true

module RDoculous
  module Sources
    EXAMPLES = "examples/**/*.{rb,md}"

    RUBY_EXAMPLES = "examples/**/*.rb"

    EXAMPLE_SIGNATURES = "sig/examples/**/*.rbs"

    PATTERNS = ["{README,README.*}", "*.md", "{doc,docs}/**/*.{md,rdoc}", "lib/**/*.rb", "sig/**/*.rbs", EXAMPLES].freeze

    MAIN_PAGES = %w[README.md README.markdown README.rdoc README.txt README].freeze

    def self.include?(path) = PATTERNS.any? { Glob.match?(it, path) } && !example_signature?(path)

    def self.example_signature?(path) = Glob.match?(EXAMPLE_SIGNATURES, path)

    def self.example?(path) = Glob.match?(EXAMPLES, path)

    def self.ruby_example?(path) = Glob.match?(RUBY_EXAMPLES, path)

    def self.main_page(paths) = MAIN_PAGES.find { paths.include?(it) }
  end
end
