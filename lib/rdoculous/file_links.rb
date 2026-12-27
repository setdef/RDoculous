# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  module FileLinks
    def gen_url(url, text) = super.tap { note(CGI.unescapeHTML(url)) }

    def handle_RDOCLINK(url) = super.tap { |html| RDocImage.new(text: url).source&.then { note_image(it, html.to_s) } }

    private def note_image(url, html)
      note_itself(url)
      note_written(html)
    end

    private def note(url) = @context.store.note_file(file_link(url))

    private def note_itself(url) = @context.store.note_file_itself(file_link(url))

    private def file_link(url) = FileLink.new(url:, page: @from_path)
  end
end
