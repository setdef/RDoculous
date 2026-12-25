# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class PageUrl < Data.define(:text, :path, :file)
    def from_page = RootUrl.new(text: FileUrl.new(text:, folder:).from_root, page: path).relative

    private def folder = (path == Page::MAIN) ? File.dirname(file.full_name) : "."
  end
end
