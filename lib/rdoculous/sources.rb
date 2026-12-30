# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Sources < Data.define(:main_page, :excluded, :sections)
    def initialize(main_page:, excluded: [], sections: Sections::DEFAULT) = super

    DEFAULT = new(main_page: MainPage::DEFAULT)

    def self.page?(path) = GitHubMarkdown::Choice::FILE.match?(path) || File.extname(path) == ".rdoc"

    def excludes?(path) = excluded.any? { it.covers?(path) }
  end
end
