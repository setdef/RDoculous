# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class InlineHtml
      class Void < Data.define(:attributes)
        def node = image || Commonmarker::Node.new(:linebreak)

        private def image = attributes["src"]&.then { Nodes.holding(:image, [alt], url: it) }

        private def alt = Nodes.text(attributes.fetch("alt", ""))
      end
    end
  end
end
