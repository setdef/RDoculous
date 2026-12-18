# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Cell < Data.define(:node)
        def html = "<td>#{Value.of(node).html}</td>"
      end
    end
  end
end
