# frozen_string_literal: true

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
