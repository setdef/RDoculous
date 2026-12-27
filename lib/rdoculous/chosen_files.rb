# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ChosenFiles < Data.define(:sources, :main_page, :documented, :doubtful)
    def among(paths) = with_main_page(paths.reject { sources.excludes?(it) })

    private def with_main_page(kept) = main_page.opening(kept.select { selected?(it) }, from: kept)

    private def selected?(path) = documented.include?(path) || (sections.selects?(path) && cleared?(path))

    private def cleared?(path) = !doubtful.include?(path) || sections.names?(path)

    private def sections = sources.sections
  end
end
