# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Switch
      attr_reader :github_markdown

      def render_markdown_with(markdown) = @github_markdown = markdown
    end
  end
end

RDoc::Options.prepend(RDoculous::GitHubMarkdown::Switch)
