# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class EntryLink < Data.define(:entry, :page)
      def paragraph = MarkdownFiles::Nodes.paragraph([link, MarkdownFiles::Nodes.text(entry.note)])

      private def link = MarkdownFiles::Nodes.named_link(entry.to(page), entry.name)
    end
  end
end
