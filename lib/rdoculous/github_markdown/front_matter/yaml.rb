# frozen_string_literal: true

require "psych"

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Yaml < Data.define(:text)
        def mapping
          root.then { Mapped.new(node: it) if it.is_a?(Psych::Nodes::Mapping) }
        rescue Psych::SyntaxError
          nil
        end

        def to_s = (mapping ? emitted : text).rstrip

        # Psych leaves out the comments, which the page doesn't show either. It
        # folds a long value unless its lines may have any width.
        private def emitted = Psych.parse_stream(text).yaml(nil, { line_width: -1 })

        private def root
          document, another = Psych.parse_stream(text).children
          document&.root unless another
        end
      end
    end
  end
end
