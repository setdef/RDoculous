# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Raw < Data.define(:element)
        def nodes(prose) = prose.raw(element.parts.join("\n"))
      end
    end
  end
end
