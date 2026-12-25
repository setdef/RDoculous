# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class FrontPage < Data.define(:look)
      FOLDER = SiteFolder.new([Counterpart.path(Page::MAIN)])

      def folder = FOLDER

      def write(site) = folder.in(site).binwrite(text(links(site)))

      private def text(links) = Manuscript.new(blocks: LinkList.new(title:, links:).blocks).text

      private def title = "#{look.name} documentation"

      private def links(site) = look.versions.to_h { first_page(it, site).entry }

      private def first_page(version, site) = FirstPage.new(link: look.switcher.link_to(version), file: FirstFile.new(version:, site:))
    end
  end
end
