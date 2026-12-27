# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Sources < Data.define(:main_page, :excluded, :sections, :documented, :pages_folder)
    GUIDES = "{doc,docs}/**/*.{md,rdoc}"

    REFERENCE = "{lib/**/*.rb,sig/**/*.rbs}"

    PAGES = "**/*.{md,rdoc}"

    DOCUMENTED = GlobPattern.new(text: "{README,README.*,*.{md,rdoc},#{GUIDES},#{REFERENCE}}")

    def initialize(main_page:, excluded: [], sections: Sections::DEFAULT, documented: DOCUMENTED, pages_folder: PagesFolder::NONE) = super

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.page?(path) = Glob.match?(PAGES, path)

    def self.reference?(path) = Glob.match?(REFERENCE, path)

    def include?(path) = selected?(path) && !excludes?(path)

    def among(paths) = paths.select { include?(it) }

    def excludes?(path) = excluded.any? { it.covers?(path) }

    private def selected?(path) = documented.include?(path) || selectors.any? { it.selects?(path) }

    private def selectors = [main_page, sections, pages_folder]
  end
end
