# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class FrontPage < Data.define(:look)
      FILE = Counterpart.path(Page::MAIN)

      FOLDER = SiteFolder.new([FILE])

      def folder = FOLDER

      def write(site) = folder.in(site).binwrite(text(links))

      private def text(links) = Manuscript.new(blocks: LinkList.new(title:, links:).blocks).text

      private def title = "#{look.name} documentation"

      private def links = look.versions.to_h { entry(it) }

      private def entry(version) = [version.folder.join(FILE), look.switcher.link_to(version).name]
    end
  end
end
