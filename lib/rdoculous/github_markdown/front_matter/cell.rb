# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Cell < Data.define(:node)
        def html = "<td>#{Value.of(node).html}</td>"
      end
    end
  end
end
