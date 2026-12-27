# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ChosenFiles < Data.define(:sources, :main_page, :documented, :doubtful, :pages_folder)
    def among(paths) = paths.select { selected?(it) && !sources.excludes?(it) }

    private def selected?(path) = documented.include?(path) || selectors(path).any? { it.selects?(path) }

    # A section's pattern can cover a private file that nobody knew was there.
    private def selectors(path) = cleared?(path) ? [main_page, sections, pages_folder] : [main_page, pages_folder]

    private def cleared?(path) = !doubtful.include?(path) || sections.names?(path)

    private def sections = sources.sections
  end
end
