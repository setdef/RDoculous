# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Mapped < Data.define(:node)
        def html = Table.new(rows:).html

        private def rows = pairs.map { Row.of(it).html }

        private def pairs = node.children.each_slice(2)
      end
    end
  end
end
