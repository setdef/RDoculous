# frozen_string_literal: true

module RDoculous
  module Sources
    GUIDES = "{doc,docs}/**/*.{md,rdoc}"

    PATTERNS = ["{README,README.*}", "*.md", GUIDES, "lib/**/*.rb", "sig/**/*.rbs", Examples::PATTERN].freeze

    def self.include?(path) = PATTERNS.any? { Glob.match?(it, path) } && !Examples.signature?(path)

    def self.guide?(path) = Glob.match?(GUIDES, path)
  end
end
