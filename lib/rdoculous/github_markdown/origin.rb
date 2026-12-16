# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Origin < Data.define(:markdown, :file)
      def html(root, page:) = reading { markdown.html(root, page:) }

      def reading(&) = HtmlPage::Ambiguity.guard(file, &)
    end
  end
end
