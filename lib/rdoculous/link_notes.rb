# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LinkNotes
    # RDoc's formatter passes each URL, name, and heading's id through these
    # three. A name without rdoc-ref: is a link only when RDoc finds it.

    def gen_url(url, text) = super.tap { note_written(it) unless RDocImage.dropped?(it, text) }

    def link(name, *, **options) = super.tap { note_reference(name, it) if options[:rdoc_ref] }

    def deduplicate_heading_id(id) = super.tap { noted_page.anchor(it) }

    def note_page(html) = noted_page.html(html)

    private def note_reference(name, html) = html ? note_written(html) : in_markup { note_missing(name) }

    # AnotherPage turns off the option that the formatter has.
    private def note_missing(name) = (noted_page.missing_reference(name) if @context.store.options.warn_missing_rdoc_ref)

    private def note_written(html) = in_markup { note_links(html) }

    private def in_markup = (yield unless PlainFile.text_of?(@context))

    private def note_links(html) = noted_page.html(html)

    private def noted_page = @context.store.page_notes.of(@from_path)
  end
end
