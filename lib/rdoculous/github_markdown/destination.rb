# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Destination < Data.define(:url, :page, :store, :own)
      def anchor(fragment) = reached&.anchor(fragment) || fragment

      private def reached = (page_text unless address.elsewhere?)

      private def page_text = (page == address.target) ? own : file_text

      private def file_text = RunFile.new(store:, path: address.target).page_text

      private def address = Url.new(text: url, page:)
    end
  end
end
