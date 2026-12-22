# frozen_string_literal: true

module RDoculous
  module HtmlPage
    class Srcset < Data.define(:text)
      DESCRIPTOR = /\A\d+(?:\.\d+)?[wx],?\z/

      def urls = words.select(&:url?).map(&:url)

      def map_urls(&) = text.gsub(/\S+/) { Word.new(text: it).lead(&) }

      private def words = text.split.map { Word.new(text: it) }
    end
  end
end
