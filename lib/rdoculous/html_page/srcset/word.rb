# frozen_string_literal: true

module RDoculous
  class HtmlPage
    class Srcset
      class Word < Data.define(:text)
        def url? = !DESCRIPTOR.match?(text)

        def url = text.delete_suffix(",")
      end
    end
  end
end
