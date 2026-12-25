# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Listed < Data.define(:node)
        def html = Table.new(rows: ["<tr>#{cells}</tr>"]).html

        private def cells = node.children.sum("") { Cell.new(node: it).html }
      end
    end
  end
end
