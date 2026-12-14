# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module PageLinks
    def gen_url(url, text) = super(led(FileLink.new(url: CGI.unescapeHTML(url), page: @from_path)) || url, text)

    # RDoc gives gen_url the URL escaped for HTML, and writes into the page
    # the URL that gen_url gets. A link to a file without a page goes to RDoc
    # as a link: URL, which RDoc leads from the page without sending it to a
    # page named after the file.
    private def led(link) = (@context.store.linked_page(link) || link.unpaged)&.then { CGI.escapeHTML(it) }
  end
end
