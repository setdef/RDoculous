# frozen_string_literal: true

module RDoculous
  module LinkNotes
    def gen_url(url, text) = super.tap { page_notes.html(@from_path, it) }

    def accept_raw(raw) = super.tap { page_notes.html(@from_path, raw.parts.join("\n")) }

    def deduplicate_heading_id(id) = super.tap { page_notes.anchor(@from_path, it) }

    def note_page(html) = page_notes.html(@from_path, html)

    private def page_notes = @context.store.page_notes
  end
end
