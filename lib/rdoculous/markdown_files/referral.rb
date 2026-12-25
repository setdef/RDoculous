# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Referral < Data.define(:look, :page)
      def nodes = [Nodes.text(" The latest version is #{latest.label}#{lead}"), link, Nodes.text(".")]

      private def link = Nodes.named_link(url, name)

      private def url = RelativeUrl.between(here, latest.folder.join(file))

      private def here = look.folder.join(page)

      private def latest = look.switcher.latest
    end
  end
end
