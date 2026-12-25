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

    def gen_url(url, text) = super.tap { page_notes.html(@from_path, it) }

    def accept_raw(raw) = super.tap { page_notes.html(@from_path, raw.parts.join("\n")) }

    def deduplicate_heading_id(id) = super.tap { page_notes.anchor(@from_path, it) }

    def note_page(html) = page_notes.html(@from_path, html)

    private def page_notes = @context.store.page_notes
  end
end
