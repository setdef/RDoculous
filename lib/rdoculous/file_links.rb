# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  module FileLinks
    # RDoc::Markup::ToHtml#handle_RDOCLINK ends an image's source at the first
    # colon that no slash follows.
    IMAGE = %r{\Ardoc-image:((?:[^:]|:/)*)}

    def gen_url(url, text) = super.tap { note(CGI.unescapeHTML(url)) }

    def handle_RDOCLINK(url) = super.tap { |html| url[IMAGE, 1]&.then { note_image(it, html.to_s) } }

    private def note_image(url, html)
      note(url)
      @context.store.page_notes.of(@from_path).html(html)
    end

    private def note(url) = @context.store.note_file(FileLink.new(url:, page: @from_path))
  end
end
