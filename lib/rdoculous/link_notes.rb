# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LinkNotes
    # RDoc's formatter passes each URL, block of raw HTML, and heading's id
    # through these three. A cross-reference skips gen_url, and leads only to a
    # page that RDoc has.

    def gen_url(url, text) = super.tap { noted_page.html(it) }

    def accept_raw(raw) = super.tap { noted_page.html(raw.parts.join("\n")) }

    def deduplicate_heading_id(id) = super.tap { noted_page.anchor(it) }

    def note_page(html) = noted_page.html(html)

    private def noted_page = @context.store.page_notes.of(@from_path)
  end
end
