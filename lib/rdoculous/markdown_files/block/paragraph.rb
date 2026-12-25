# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Paragraph < Data.define(:element)
        def nodes(prose) = [Nodes.paragraph(prose.paragraph(element))]
      end
    end
  end
end
