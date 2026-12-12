# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module FileLinks
    # The source of an image in RDoc's markup, which RDoc ends at the first
    # colon that no slash follows (RDoc::Markup::ToHtml#handle_RDOCLINK).
    IMAGE = %r{\Ardoc-image:((?:[^:]|:/)*)}

    def gen_url(url, text) = super.tap { note(CGI.unescapeHTML(url)) }

    def handle_RDOCLINK(url) = super.tap { url[IMAGE, 1]&.then { note(it) } }

    private def note(url) = file(url)&.then { linked_files << it }

    private def file(url) = FileLink.new(url:, page: version_page).file

    private def linked_files = @context.store.linked_files
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::FileLinks)
