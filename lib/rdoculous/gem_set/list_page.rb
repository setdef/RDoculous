# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class ListPage < Data.define(:list)
      def folder = SiteFolder::ROOT

      def write(site) = File.write(File.join(site, Page::MAIN), page(styled(site)))

      private def page(style) = list.template.render(locals(style))

      private def styled(site) = list.style(List::FOLDER.in(site).to_s)

      private def locals(style) = { **about_the_list, **List::SCRIPT, **style.head_links(List::FOLDER, List::FOLDER).to_h }

      private def about_the_list = { name: list.name, gems: list.in_order, canonical_url: list.address, markdown_actions: Index::ACTIONS }
    end
  end
end
