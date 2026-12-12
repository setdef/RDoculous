# frozen_string_literal: true

module RDoculous
  class HtmlPage
    class Srcset < Data.define(:text)
      # A width or density descriptor, which no URL has the form of.
      DESCRIPTOR = /\A\d+(?:\.\d+)?[wx],?\z/

      def urls = words.grep_v(DESCRIPTOR).map { it.delete_suffix(",") }

      private def words = text.split
    end
  end
end
