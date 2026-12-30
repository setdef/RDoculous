# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    module Rewrites
      KINDS = { FrontMatter => :frontmatter, CodeBlock => :code_block, VideoParagraph => :paragraph, CheckboxParagraph => :paragraph }.freeze

      def self.rewrite(root) = root.tap { KINDS.each { |kind, type| show(kind, Nodes.of(root, type)) } }

      private_class_method def self.show(kind, nodes) = nodes.each { kind.new(node: it).show }
    end
  end
end
