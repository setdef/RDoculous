# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class PageUrl < Data.define(:text, :path, :file)
    def from_page = file.store.from_page(from_folder, path)

    def from_folder = FileUrl.new(text:, folder:).from_root

    # From the page's folder, that of its file. They differ for a main page in a
    # folder, and where the file's folder has a dot in its name.
    private def folder = RelativeUrl.folder(path, file.full_name)
  end
end
