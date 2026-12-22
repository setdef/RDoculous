# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Untitled < Data.define(:document, :titles)
      def to_document
        # RDoc keeps the parsed document for later reads, so it has to stay
        # whole.
        RDoc::Markup::Document.new(*untitled(document.parts))
      end

      private def untitled(parts)
        first, *rest = parts
        case first
        when RDoc::Markup::Document then [with(document: first).to_document, *rest]
        when RDoc::Markup::Heading then title?(first.plain_html) ? rest : parts
        else parts
        end
      end

      private def title?(html) = titles.include?(html)
    end
  end
end
