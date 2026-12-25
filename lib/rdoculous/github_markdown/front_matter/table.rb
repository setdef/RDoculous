# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Table < Data.define(:rows)
        def html = "<table><tbody>#{rows.join}</tbody></table>"
      end
    end
  end
end
