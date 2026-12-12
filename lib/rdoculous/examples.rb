# frozen_string_literal: true

module RDoculous
  module Examples
    PATTERN = "examples/**/*.{rb,md}"

    RUBY = "examples/**/*.rb"

    SIGNATURES = "sig/examples/**/*.rbs"

    def self.include?(path) = Glob.match?(PATTERN, path)

    def self.outside(files) = files.slice(*files.keys.reject { include?(it) })

    def self.ruby?(path) = Glob.match?(RUBY, path)

    def self.signature?(path) = Glob.match?(SIGNATURES, path)
  end
end
