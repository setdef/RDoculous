# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Index
    class Locals < Data.define(:look)
      def to_h = { name: look.name, versions:, canonical_url:, libraries: shared.join(Libraries::NAME), markdown_actions: ACTIONS, **head_links.to_h }

      private def versions = look.versions.map { Entry.of(it, latest:) }

      private def head_links = look.style.head_links(latest.folder, shared)

      private def shared = look.location.shared.folder

      private def latest = look.switcher.latest

      private def canonical_url = look.address(Page::MAIN)
    end
  end
end
