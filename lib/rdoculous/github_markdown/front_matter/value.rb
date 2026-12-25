# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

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
