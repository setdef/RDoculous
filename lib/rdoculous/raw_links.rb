# frozen_string_literal: true

module RDoculous
  module RawLinks
    def accept_raw(raw) = super.tap { note_tags(raw.parts.join("\n")) }

    private def note_tags(html) = HtmlPage::Ambiguity.guard(@from_path) { HtmlPage::Tag.urls(html).each { note(it) } }
  end
end
