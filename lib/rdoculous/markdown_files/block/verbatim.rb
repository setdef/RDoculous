# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Verbatim < Data.define(:element)
        def nodes(prose) = [Nodes.fence(language(prose).to_s, code)]

        private def language(prose) = element.format || prose.language(code)

        private def code = element.text.rstrip
      end
    end
  end
end
