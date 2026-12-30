# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Index < Data.define(:look, :template)
    ACTIONS = Theme::Actions.new(file: MarkdownFiles::Counterpart.path(Page::MAIN)).at("front").freeze

    def folder = SiteFolder::ROOT

    def write(site) = File.write(File.join(site, "index.html"), template.render(locals))

    private def locals = { name: look.name, versions:, canonical_url:, libraries: shared.join(Libraries::NAME), markdown_actions: ACTIONS, **head_links.to_h }

    private def versions = look.versions.map { Entry.of(it, latest:) }

    private def head_links = look.style.head_links(latest.folder, shared)

    private def shared = look.location.shared.folder

    private def latest = look.switcher.latest

    private def canonical_url = look.address(Page::MAIN)
  end
end
