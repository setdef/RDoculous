# frozen_string_literal: true

module RDoculous
  class MarkdownImage < Data.define(:link)
    BRACED = /\{rdoc-image:[^{}]+\}/

    SPACE = /\s/

    BRACE = /[{}]/

    ESCAPED = Regexp.union(RDoc::Markup::InlineParser::ESCAPING_CHARS.chars)

    def self.unbrace(text) = text.gsub(BRACED) { it[1...-1] }

    def to_s = braced? ? "{#{markup}}" : markup

    private def braced? = SPACE.match?(alt) && !BRACE.match?(alt)

    private def markup = "#{source}:#{alt.gsub(ESCAPED) { "\\#{it}" }}"

    private def source = link[FileLinks::IMAGE].to_s

    private def alt = PlainText.of(written_alt).to_s

    private def written_alt = link.delete_prefix(source).delete_prefix(":")
  end
end
