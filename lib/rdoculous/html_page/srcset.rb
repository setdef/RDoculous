# frozen_string_literal: true

module RDoculous
  class HtmlPage
    class Srcset < Data.define(:text)
      # A width or density descriptor, which no URL has the form of.
      DESCRIPTOR = /\A\d+(?:\.\d+)?[wx],?\z/

      def urls = words.select(&:url?).map(&:url)

      private def words = text.split.map { Word.new(text: it) }
    end
  end
end
