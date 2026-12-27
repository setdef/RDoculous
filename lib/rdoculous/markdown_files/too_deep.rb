# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class TooDeep < Data.define(:path)
      REASON = "This page has lists that nest too deep for Markdown. Its text is on "

      def blocks = [Nodes.paragraph([Nodes.text(REASON), Nodes.named_link(File.basename(path), "the page in HTML"), Nodes.text(".")])]
    end
  end
end
