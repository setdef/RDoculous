# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module PageLinks
    def gen_url(url, text)
      page = linked_page(CGI.unescapeHTML(url))
      # RDoc gives gen_url the URL escaped for HTML, and writes into the page
      # the URL that gen_url gets.
      page ? super(CGI.escapeHTML(page), text) : super
    end

    private def linked_page(url) = @context.store.linked_page(FileLink.new(url:, page: version_page))
  end
end
