# frozen_string_literal: true

require "psych"

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      module Value
        KINDS = {
          Psych::Nodes::Mapping => Mapped,
          Psych::Nodes::Sequence => Listed,
          Psych::Nodes::Alias => Referenced,
          Psych::Nodes::Scalar => Written,
        }.freeze

        def self.of(node) = KINDS.fetch(node.class).new(node:)
      end
    end
  end
end
