# frozen_string_literal: true

require "cgi/escape"
require "psych"

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Text < Data.define(:literal)
        def html = blank? ? "" : "#{mapped&.html || code}\n"

        private def blank? = body.strip.empty?

        private def mapped = root.then { Mapped.new(node: it) if it.is_a?(Psych::Nodes::Mapping) }

        private def root
          document, another = documents
          document&.root unless another
        end

        private def documents
          Psych.parse_stream(body).children
        rescue Psych::SyntaxError
          []
        end

        private def code = "<pre><code>#{CGI.escapeHTML(body)}</code></pre>"

        private def body = lines.take_while { it.chomp != DELIMITER }.join

        private def lines = literal.lines.drop(1)
      end
    end
  end
end
