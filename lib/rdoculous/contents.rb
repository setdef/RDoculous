# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Contents < Data.define(:roots, :prefix, :current)
    LIST = Template.read("theme/list.html.erb")

    def list(folder, kind) = LIST.result_with_hash(contents: self, folder:, kind:)

    def href(page) = link(page.path)

    def current?(page) = page.path == current

    def open?(folder) = folder.listed_pages.any? { current?(it) }

    def open_section?(root) = open?(root) || !closes_other_sections?

    def closes_other_sections? = roots.any? { it.naming.closes_other_sections? && open?(it) }

    private def link(path) = "#{prefix}/#{path}"
  end
end
