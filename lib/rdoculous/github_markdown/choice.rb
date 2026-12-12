# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Choice
      FILE = /\.md\z/i

      def for(top_level, content, options, stats)
        markdown = options.github_markdown
        return super unless markdown && FILE.match?(top_level.relative_name)

        Parser.new(top_level, content, options, stats, markdown)
      end
    end
  end
end

RDoc::Parser.singleton_class.prepend(RDoculous::GitHubMarkdown::Choice)
