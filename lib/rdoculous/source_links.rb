# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module SourceLinks
    def gen_url(url, text)
      page = reference_page(CGI.unescapeHTML(url))
      page ? super(page, text) : super
    end

    private def reference_page(url) = FileLink.new(url:, page: version_page).class_page(@context.store.class_pages)
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::SourceLinks)
