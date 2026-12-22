# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Rewrites
      KINDS = [FrontMatter, CodeBlock, VideoParagraph].freeze

      def self.rewrite(root) = root.tap { KINDS.each { |kind| kind.rewrite(root) } }
    end
  end
end
