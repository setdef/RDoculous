# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Href < Data.define(:url, :page, :store)
      # The query and the fragment of a URL.
      REST = /[?#].*/m

      def to_s = (page_link unless FileUrl::NO_PATH.match?(url)) || url

      private def page_link = reference || main_page || rdoc_page

      private def reference = class_module&.then { from_page(it.path) }

      private def class_module = source&.then { store.class_pages.documenting(it) }

      private def source = FileLink.new(url:, page:).source

      private def main_page = (with_rest(in_version(Page::MAIN)) if main_file == target)

      private def main_file = options.main_page&.then { in_version(it) }

      private def rdoc_page = (with_rest(RDoc::TopLevel.new(target).http_url) if page_file?)

      private def page_file? = FileLink::PAGE.match?(target) && !Url::OUTSIDE.match?(target)

      private def target = Url.new(text: url, page:).target

      private def with_rest(path) = "#{from_page(path)}#{url[REST]}"

      private def in_version(path) = options.in_version(path)

      private def from_page(path) = RDoc::Markup::ToHtml.gen_relative_url(page, path)

      private def options = store.options
    end
  end
end
