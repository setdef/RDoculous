# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Heading < Data.define(:element)
        def nodes(prose) = [prose.heading(element.level, element.text)]
      end
    end
  end
end
