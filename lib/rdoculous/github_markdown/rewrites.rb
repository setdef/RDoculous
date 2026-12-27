# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    module Rewrites
      KINDS = [FrontMatter, CodeBlock, VideoParagraph, CheckboxParagraph].freeze

      def self.rewrite(root) = root.tap { KINDS.each { |kind| kind.rewrite(root) } }
    end
  end
end
