# frozen_string_literal: true

module RDoculous
  class FileLink < Data.define(:url, :page)
    # RDoc::Markup::ToHtml#gen_url sends a link to a file of one of these
    # kinds to the file's page.
    PAGE = /\.(?:rb|rdoc|md)\z/i

    # The query and the fragment of a URL.
    REST = /[?#].*/m

    def in_version = (target unless elsewhere? || Url::OUTSIDE.match?(target))

    def with_rest(path) = "#{from_page(path)}#{url[REST]}"

    def unpaged = ("link:#{address.from_root}" if in_version && PAGE.match?(target))

    private def from_page(path) = RDoc::Markup::ToHtml.gen_relative_url(page, path)

    private def elsewhere? = address.elsewhere? || url.start_with?("#")

    private def target = address.target

    private def address = Url.new(text: url, page:)
  end
end
