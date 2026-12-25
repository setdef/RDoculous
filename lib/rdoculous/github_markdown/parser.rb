# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Parser < RDoc::Parser
      include RDoc::Parser::Text

      HIDDEN = /<!--.*?-->/m

      def initialize(top_level, content, options, stats, markdown)
        super(top_level, content, options, stats)
        @file = top_level
        @text = content
        @markdown = markdown
      end

      def scan = @file.tap { it.comment = comment }

      private def comment = RDoc::Comment.new(@text.gsub(HIDDEN, ""), @file).tap { it.document = document }

      private def document = @markdown.document(@text, file: @file.relative_name)
    end
  end
end
