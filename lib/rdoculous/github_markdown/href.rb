# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Href < Data.define(:url, :page, :store, :own)
      # The query and the fragment of a URL.
      REST = /[?#].*/m

      def to_s = Anchored.new(url: link, destination: Destination.new(url:, page:, store:, own:)).to_s

      private def link = (page_link unless FileUrl::NO_PATH.match?(url)) || url

      private def page_link = reference || file_page&.then { with_rest(it) }

      private def reference = class_module&.then { from_page(it.path) }

      private def class_module = (store.class_pages.documenting(target) if FileLink::SOURCE.match?(target))

      private def file_page = FilePage.new(file: target, options: store.options).path

      private def target = Url.new(text: url, page:).target

      private def with_rest(path) = "#{from_page(path)}#{url[REST]}"

      private def from_page(path) = RDoc::Markup::ToHtml.gen_relative_url(page, path)
    end
  end
end
