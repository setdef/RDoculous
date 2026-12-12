# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module SourceLinks
    def gen_url(url, text)
      page = reference_page(CGI.unescapeHTML(url))
      page ? super(page, text) : super
    end

    private def reference_page(url) = class_module(url)&.then { RDoc::Markup::ToHtml.gen_relative_url(@from_path, it.path) }

    private def class_module(url) = source(url)&.then { class_pages.documenting(it) }

    private def class_pages = ClassPages.new(@context.store)

    private def source(url) = FileLink.new(url:, page: @from_path).source
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::SourceLinks)
