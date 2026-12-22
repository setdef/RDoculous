# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Counterpart < Data.define(:page, :pages)
      EXTENSION = /\A[^?#]*\K\.html(?=\z|[?#])/

      def self.path(page) = page.sub(EXTENSION, ".md")

      def of(url) = Url.new(text: url, page:).leads_to?(pages) ? Counterpart.path(url) : url
    end
  end
end
