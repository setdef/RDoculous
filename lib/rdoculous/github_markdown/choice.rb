# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Choice
      FILE = /\.md\z/i

      MARKDOWN = GitHubMarkdown.new(sanitizer: Sanitizer.new)

      def for(top_level, content, options, stats) = FILE.match?(top_level.relative_name) ? Parser.new(top_level, content, options, stats, MARKDOWN) : super

      def binary?(file) = !FILE.match?(file) && super
    end
  end
end

RDoc::Parser.singleton_class.prepend(RDoculous::GitHubMarkdown::Choice)
