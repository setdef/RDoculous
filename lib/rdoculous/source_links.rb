# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module SourceLinks
    def gen_url(url, text)
      page = reference_page(CGI.unescapeHTML(url))
      page ? super(page, text) : super
    end

    private def reference_page(url) = @context.store.class_page(FileLink.new(url:, page: version_page))
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::SourceLinks)
