# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Enclosure
      module Names
        FORMATTING = %w[a b code em i s small strike strong tt].freeze

        INLINE = %w[abbr bdo cite del dfn ins kbd mark picture q rp rt ruby samp span sub sup time var video].freeze

        BLOCKS = %w[blockquote dd details div dl dt figcaption figure h1 li ol pre section summary ul].freeze

        ROWS = %w[tbody tfoot thead tr].freeze

        CELLS = %w[caption td th].freeze
      end
    end
  end
end
