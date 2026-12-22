# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module FileLinks
    # RDoc::Markup::ToHtml#handle_RDOCLINK ends an image's source at the first
    # colon that no slash follows.
    IMAGE = %r{\Ardoc-image:((?:[^:]|:/)*)}

    def gen_url(url, text) = super.tap { note(CGI.unescapeHTML(url)) }

    def handle_RDOCLINK(url) = super.tap { url[IMAGE, 1]&.then { note(it) } }

    private def note(url) = @context.store.note_file(FileLink.new(url:, page: @from_path))
  end
end
