# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class RootedSrcsets < RootedUrls
      def initialize = super("srcset")

      private def led(text) = HtmlPage::Srcset.new(text:).map_urls { super(it) }
    end
  end
end
