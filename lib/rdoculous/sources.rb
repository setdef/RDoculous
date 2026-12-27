# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Sources < Data.define(:main_page, :excluded, :sections, :documented)
    PAGES = %w[.md .rdoc].freeze

    def initialize(main_page:, excluded: [], sections: Sections::DEFAULT, documented: Set[]) = super

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.page?(path) = PAGES.include?(File.extname(path))

    def among(paths) = with_main_page(paths.reject { excludes?(it) })

    def excludes?(path) = excluded.any? { it.covers?(path) }

    private def with_main_page(kept) = main_page.opening(kept.select { selected?(it) }, from: kept)

    private def selected?(path) = documented.include?(path) || sections.selects?(path)
  end
end
