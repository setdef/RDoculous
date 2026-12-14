# frozen_string_literal: true

module RDoculous
  module Examples
    FOLDER = "examples"

    PATTERN = "#{FOLDER}/**/*.md".freeze

    SIGNATURES = "sig/#{FOLDER}/**/*.rbs".freeze

    def self.signature?(path) = Glob.match?(SIGNATURES, path)
  end
end
