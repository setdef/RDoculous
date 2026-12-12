# frozen_string_literal: true

module RDoculous
  class SearchEntry < Data.define(:file)
    TYPE = "example"

    def self.examples(files) = of(files).select(&:example?).map(&:to_index)

    def self.of(files) = files.map { new(it) }

    def example? = Examples.include?(name)

    def to_index = { name:, full_name: name, type: TYPE, path: file.path, snippet: file.search_snippet }

    private def name = file.full_name
  end
end
