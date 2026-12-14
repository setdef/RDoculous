# frozen_string_literal: true

module RDoculous
  module Examples
    SIGNATURES = "sig/examples/**/*.rbs"

    def self.signature?(path) = Glob.match?(SIGNATURES, path)
  end
end
