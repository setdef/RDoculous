# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Comment < RDoc::Comment
      def self.of(document, file) = new(document.introduction, file).tap { it.document = document }

      def self.description(comment) = comment.is_a?(Comment) ? comment.text : yield
    end
  end
end
