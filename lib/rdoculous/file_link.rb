# frozen_string_literal: true

module RDoculous
  class FileLink < Data.define(:url, :page)
    # RDoc::Markup::ToHtml#gen_url sends a link to a file of one of these
    # kinds to the file's page.
    PAGE = /\.(?:rb|rdoc|md)\z/i

    SOURCE = %r{\A(?:lib/.+\.rb|sig/.+\.rbs)\z}

    UNCOPIED = Regexp.union(Url::OUTSIDE, PAGE, SOURCE)

    # The query and the fragment of a URL.
    REST = /[?#].*/m

    def file = (target unless elsewhere? || UNCOPIED.match?(target))

    def source = (target if SOURCE.match?(target))

    def class_page(class_pages) = class_module(class_pages)&.then { from_page(it.path) }

    def in_version = (target unless elsewhere? || Url::OUTSIDE.match?(target))

    def with_rest(path) = "#{from_page(path)}#{url[REST]}"

    private def from_page(path) = RDoc::Markup::ToHtml.gen_relative_url(page, path)

    private def class_module(class_pages) = source&.then { class_pages.documenting(it) }

    private def elsewhere? = address.elsewhere? || url.start_with?("#")

    private def target = address.target

    private def address = Url.new(text: url, page:)
  end
end
