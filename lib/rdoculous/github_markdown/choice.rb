# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    module Choice
      FILE = /\.(?:md|markdown)\z/i

      MARKDOWN = GitHubMarkdown.new(sanitizer: Sanitizer.new)

      def for(top_level, content, options, stats) = FILE.match?(top_level.relative_name) ? Parser.new(top_level, content, options, stats, MARKDOWN) : super

      def binary?(file) = !FILE.match?(file) && super
    end
  end
end
