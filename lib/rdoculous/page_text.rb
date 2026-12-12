# frozen_string_literal: true

module RDoculous
  class PageText < Data.define(:file, :document)
    def self.of(file)
      document = file.parse(file.comment)
      document.is_a?(GitHubMarkdown::Document) ? document : new(file:, document:)
    end

    def title = document.table_of_contents.first&.plain_html

    def anchor(fragment) = fragment

    def snippet = file.search_snippet
  end
end
