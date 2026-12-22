# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Rewrites
      # The kinds of node whose HTML commonmarker doesn't write as GitHub
      # does, each of which replaces its nodes in a parsed document.
      KINDS = [FrontMatter, CodeBlock, VideoParagraph].freeze

      def self.rewrite(root) = root.tap { KINDS.each { |kind| kind.rewrite(root) } }
    end
  end
end
