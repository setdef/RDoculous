# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Link < Target
      def lead_from(rendering) = node.url = rendering.href(url)
    end
  end
end
