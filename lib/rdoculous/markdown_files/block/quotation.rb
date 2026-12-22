# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Quotation < Data.define(:element)
        def nodes(prose) = [Nodes.holding(:block_quote, prose.blocks(element.parts))]
      end
    end
  end
end
