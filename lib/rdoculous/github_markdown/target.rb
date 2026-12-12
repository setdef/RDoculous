# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Target < Data.define(:node, :url)
      def self.of(node) = new(node:, url: node.url)
    end
  end
end
