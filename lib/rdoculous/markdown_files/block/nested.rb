# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Nested < Data.define(:element)
        def nodes(prose) = prose.blocks(element.parts)
      end
    end
  end
end
