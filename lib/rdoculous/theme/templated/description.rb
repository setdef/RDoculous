# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Description < Data.define(:klass)
        def html = untitled(document).accept(klass.formatter)

        private def document
          # RDoc keeps each comment's parsed document for later reads (RDoc
          # 8.1.0's RDoc::Comment#parse), so this builds a new document
          # without the heading and leaves RDoc's as it was. The heading is
          # left out of the markup document, before RDoc's formatter renders
          # it, so no HTML that RDoc wrote is edited.
          klass.parse(klass.comment_location)
        end

        private def untitled(document) = RDoc::Markup::Document.new(*untitled_parts(document.parts))

        private def untitled_parts(parts)
          # A comment's leading heading with the class's full name or its last
          # name, such as "= Teapot::Kettle" or "= Kettle", repeats the page's
          # title, which the left margin shows. A page has one top heading,
          # so a reader who moves by headings with a screen reader meets the
          # name once. A leading heading with any other text stays, and so
          # does every later heading. A link to the heading that this leaves
          # out leads nowhere, and the link check reports it.
          first, *rest = parts
          case first
          when RDoc::Markup::Document then [untitled(first), *rest]
          when RDoc::Markup::Heading then title?(first.plain_html) ? rest : parts
          else parts
          end
        end

        private def title?(text) = [klass.full_name, klass.name].include?(text)
      end
    end
  end
end
