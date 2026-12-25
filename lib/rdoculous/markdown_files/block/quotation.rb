# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Quotation < Data.define(:element)
        def nodes(prose) = [Nodes.holding(:block_quote, prose.blocks(element.parts))]
      end
    end
  end
end
