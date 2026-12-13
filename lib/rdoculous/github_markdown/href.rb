# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Href < Data.define(:url, :page, :store, :own)
      def to_s = Anchored.new(url: link, destination: Destination.new(url:, page:, store:, own:)).to_s

      private def link = (page_link unless FileUrl::NO_PATH.match?(url)) || url

      private def page_link = store.class_page(file_link) || file_page&.then { file_link.with_rest(it) }

      private def file_page = file_link.in_version&.then { FilePage.new(file: it, options: store.options).path }

      private def file_link = FileLink.new(url:, page:)
    end
  end
end
