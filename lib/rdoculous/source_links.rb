# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module SourceLinks
    def gen_url(url, text)
      page = reference_page(CGI.unescapeHTML(url))
      page ? super(page, text) : super
    end

    private def reference_page(url) = class_module(url)&.then { from_page(it.path) }

    private def from_page(path) = RDoc::Markup::ToHtml.gen_relative_url(version_page, path)

    private def class_module(url) = source(url)&.then { class_pages.documenting(it) }

    private def class_pages = @context.store.class_pages

    private def source(url) = FileLink.new(url:, page: version_page).source
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::SourceLinks)
