# frozen_string_literal: true

module RDoculous
  module HtmlPage
    class Srcset
      class Word < Data.define(:text)
        def url? = !DESCRIPTOR.match?(text)

        def url = text.delete_suffix(",")

        def lead = url? ? "#{yield(url)}#{text.delete_prefix(url)}" : text
      end
    end
  end
end
