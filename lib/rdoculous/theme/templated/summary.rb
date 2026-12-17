# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Summary < Data.define(:paragraph, :page)
        PARAGRAPH = %r{<p>(.*?)</p>}m

        SENTENCE = /\A.+?[.!?](?=\s|\z)/m

        def self.of(code_object) = new(code_object.description[PARAGRAPH, 1].to_s, code_object.parent.path)

        def text = prose[SENTENCE] || prose

        private def prose = plain.split.join(" ")

        private def plain = HtmlPage::Ambiguity.guard(page) { PlainText.of(paragraph) }
      end
    end
  end
end
