# frozen_string_literal: true

module RDoculous
  module RawLinks
    def accept_raw(raw) = super.tap { note_tags(raw.parts.join("\n")) }

    private def note_tags(html) = HtmlPage::Tag.urls(html).each { note(it) }
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::RawLinks)
