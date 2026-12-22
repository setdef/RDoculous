# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Untitled < Data.define(:document, :titles)
      # RDoc keeps each comment's parsed document for later reads (RDoc
      # 8.1.0's RDoc::Comment#parse), so this makes another without the
      # heading and leaves RDoc's as it was. The heading goes before RDoc's
      # formatter renders it, so no HTML that RDoc wrote is edited.
      def to_document = RDoc::Markup::Document.new(*untitled(document.parts))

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
