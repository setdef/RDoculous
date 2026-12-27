# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class FirstLine < Data.define(:title, :page, :standing)
      def node = Nodes.paragraph([home, *standing.nodes(page)])

      private def home = Nodes.named_link(first_page, "#{title} documentation")

      private def first_page = RelativeUrl.between(page, Counterpart.path(Page::MAIN))
    end
  end
end
