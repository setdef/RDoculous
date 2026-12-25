# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class TextFiles < Data.define(:files, :sidebar)
    def self.of(files, sidebar) = new(files: files.select(&:text?), sidebar:)

    def pages = Folder.root(all)

    def folders = sidebar.folders(all)

    private def all = files.map { sidebar.page_of(it) }
  end
end
