# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module FolderOfPages
    def pages_folder = @pages_folder || PagesFolder::NONE

    def main_pages = [main_page].compact.flat_map { [it, pages_folder.whole(it)] }

    # RDoc would read the folder outside the project too, and take it off the
    # files' names, on which links rest.
    private def finish_page_dir
      pages = project.inside(page_dir.to_s)
      @page_dir = nil
      add_pages(pages) if pages
    end

    private def add_pages(folder)
      files << folder
      @pages_folder = PagesFolder.at(project.relative(folder))
    end

    private def project = FolderPath.new(root.to_s)
  end
end
