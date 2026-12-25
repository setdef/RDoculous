# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class FrontPiece < Data.define(:node)
      def show(_html) = yaml.empty? ? node.delete : node.replace(block)

      private def block = Nodes.fence("yaml", yaml)

      private def yaml = GitHubMarkdown::FrontMatter::Text.new(literal: node.literal).yaml.to_s
    end
  end
end
