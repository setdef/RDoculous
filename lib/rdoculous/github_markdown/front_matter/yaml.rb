# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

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

        private def emitted
          # Psych folds a long value unless line_width is -1.
          Psych.parse_stream(text).yaml(nil, { line_width: -1 })
        end

        private def root
          document, another = Psych.parse_stream(text).children
          document&.root unless another
        end
      end
    end
  end
end
