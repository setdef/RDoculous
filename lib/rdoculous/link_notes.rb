# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LinkNotes
    # RDoc's formatter passes each URL and heading's id through these two. A
    # cross-reference skips gen_url, and leads only to a page that RDoc has.

    def gen_url(url, text) = super.tap { note_written(it) }

    def deduplicate_heading_id(id) = super.tap { noted_page.anchor(it) }

    def note_page(html) = noted_page.html(html)

    private def note_written(html) = (note_links(html) unless PlainFile.text_of?(@context))

    private def note_links(html) = noted_page.html(html)

    private def noted_page = @context.store.page_notes.of(@from_path)
  end
end
