# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module RawLinks
    def accept_raw(raw) = super.tap { note_tags(raw.parts.join("\n")) }

    private def note_tags(html) = HtmlPage::Ambiguity.tolerate(-> (reason) { @context.store.leave_html_unread(@from_path, reason) }) { read(html) }

    private def read(html)
      noted_page.html(html)
      HtmlPage::Tag.urls(html).each { note_itself(it) }
    end
  end
end
