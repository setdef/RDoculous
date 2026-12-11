# frozen_string_literal: true

module RDoculous
  module Sources
    EXAMPLES = "examples/**/*.{rb,md}"

    RUBY_EXAMPLES = "examples/**/*.rb"

    EXAMPLE_SIGNATURES = "sig/examples/**/*.rbs"

    PATTERNS = ["{README,README.*}", "*.md", "{doc,docs}/**/*.{md,rdoc}", "lib/**/*.rb", "sig/**/*.rbs", EXAMPLES].freeze

    MAIN_PAGES = %w[README.md README.markdown README.rdoc README.txt README].freeze

    def self.include?(path) = PATTERNS.any? { match?(it, path) } && !example_signature?(path)

    def self.example_signature?(path) = match?(EXAMPLE_SIGNATURES, path)

    def self.example?(path) = match?(EXAMPLES, path)

    def self.ruby_example?(path) = match?(RUBY_EXAMPLES, path)

    def self.match?(pattern, path) = File.fnmatch?(pattern, path, File::FNM_PATHNAME | File::FNM_EXTGLOB)

    def self.main_page(paths) = MAIN_PAGES.find { paths.include?(it) }
  end
end
