# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Paragraph < Data.define(:element)
        def nodes(prose) = [Nodes.paragraph(prose.paragraph(element))]
      end
    end
  end
end
