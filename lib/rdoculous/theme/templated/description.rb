# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Description < Data.define(:klass)
        def html = untitled(document).accept(klass.formatter)

        private def document = klass.parse(klass.comment_location)

        private def untitled(document) = rebuilt(document, untitled_parts(document.parts))

        private def untitled_parts(parts)
          first, *rest = parts
          case first
          when RDoc::Markup::Document then [untitled(first), *rest]
          when RDoc::Markup::Heading then title?(first.plain_html) ? rest : parts
          else parts
          end
        end

        private def title?(text) = [klass.full_name, klass.name].include?(text)

        private def rebuilt(document, parts) = RDoc::Markup::Document.new(*parts).tap { it.file = document.file }
      end
    end
  end
end
