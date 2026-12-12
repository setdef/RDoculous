# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  class GitHubMarkdown
    module Snippet
      # The length of RDoc's snippet of a page, which Aliki's search shows
      # under the page's name (RDoc::Markup::ToHtmlSnippet).
      LIMIT = 100

      def self.of(paragraph) = CGI.escapeHTML(cut(paragraph ? Text.of(paragraph) : ""))

      def self.cut(text) = (text.size > LIMIT) ? "#{text[0, LIMIT]}…" : text
    end
  end
end
