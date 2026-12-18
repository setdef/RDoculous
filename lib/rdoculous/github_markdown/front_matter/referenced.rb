# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Referenced < Data.define(:node)
        def html = CGI.escapeHTML("*#{node.anchor}")
      end
    end
  end
end
