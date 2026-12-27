# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Sources < Data.define(:main_page, :excluded, :sections)
    GUIDES = "{doc,docs}/**/*.{md,rdoc}"

    REFERENCE = "{lib/**/*.rb,sig/**/*.rbs}"

    PAGES = "**/*.{md,rdoc}"

    DOCUMENTED = GlobPattern.new(text: "{README,README.*,*.{md,rdoc},#{GUIDES},#{REFERENCE}}")

    def initialize(main_page:, excluded: [], sections: Sections::DEFAULT) = super

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.page?(path) = Glob.match?(PAGES, path)

    def self.reference?(path) = Glob.match?(REFERENCE, path)

    def excludes?(path) = excluded.any? { it.covers?(path) }
  end
end
