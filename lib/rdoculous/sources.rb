# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Sources < Data.define(:main_page, :excluded, :sections)
    PAGES = %w[.md .rdoc].freeze

    def initialize(main_page:, excluded: [], sections: Sections::DEFAULT) = super

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.page?(path) = PAGES.include?(File.extname(path))

    def excludes?(path) = excluded.any? { it.covers?(path) }
  end
end
