# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class PageUrl < Data.define(:text, :path, :file)
    def from_page = file.store.from_page(from_folder, path)

    def from_folder = FileUrl.new(text:, folder:).from_root

    private def folder = (path == Page::MAIN) ? File.dirname(file.full_name) : "."
  end
end
