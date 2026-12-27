# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ChosenFiles < Data.define(:sources, :main_page, :documented)
    def among(paths) = with_main_page(paths.reject { sources.excludes?(it) })

    private def with_main_page(kept) = main_page.opening(kept.select { selected?(it) }, from: kept)

    private def selected?(path) = documented.include?(path) || sources.sections.selects?(path)
  end
end
