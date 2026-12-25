# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Written < Data.define(:node)
        def html = CGI.escapeHTML(node.value)
      end
    end
  end
end
