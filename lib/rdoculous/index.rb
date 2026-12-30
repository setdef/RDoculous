# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Index < Data.define(:look, :template)
    ACTIONS = Theme::Actions.new(file: MarkdownFiles::Counterpart.path(Page::MAIN)).at("front").freeze

    def folder = SiteFolder::ROOT

    def write(site) = File.write(File.join(site, "index.html"), template.render(Locals.new(look:).to_h))
  end
end
