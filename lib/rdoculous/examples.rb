# frozen_string_literal: true

module RDoculous
  module Examples
    FOLDER = "examples"

    PATTERN = "#{FOLDER}/**/*.{rb,md}".freeze

    SOURCES = "#{FOLDER}/**/*.rb".freeze

    SIGNATURES = "sig/#{FOLDER}/**/*.rbs".freeze

    def self.source?(path) = Glob.match?(SOURCES, path)

    def self.signature?(path) = Glob.match?(SIGNATURES, path)
  end
end
