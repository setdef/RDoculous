# frozen_string_literal: true

require "erb"

module RDoculous
  module MarkdownFiles
    class Counterpart < Data.define(:page, :pages)
      EXTENSION = /\A[^?#]*\K\.html(?=\z|[?#])/

      def self.path(page) = page.sub(EXTENSION, ".md")

      def self.beside(page) = ERB::Util.url_encode(File.basename(path(page)))

      def of(url) = Url.new(text: url, page:).leads_to?(pages) ? Counterpart.path(url) : url
    end
  end
end
