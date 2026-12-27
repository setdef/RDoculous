# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ChosenFiles < Data.define(:sources, :main_page, :documented, :pages_folder)
    def among(paths) = paths.select { selected?(it) && !sources.excludes?(it) }

    private def selected?(path) = documented.include?(path) || selectors.any? { it.selects?(path) }

    private def selectors = [main_page, sources.sections, pages_folder]
  end
end
