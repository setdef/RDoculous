# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module PageLinks
    def gen_url(url, text)
      page = linked_page(CGI.unescapeHTML(url))
      page ? super(page, text) : super
    end

    private def linked_page(url) = @context.store.linked_page(FileLink.new(url:, page: version_page))
  end
end
