# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LinkedFiles
    def linked_files = @linked_files ||= Set.new

    def note_file(link) = link.in_version&.then { linked_files << it unless page_path(it) }

    # For a URL that stays on the file, such as an image's: a page of source that
    # with-files gives a file takes nothing from such a URL.
    def note_file_itself(link) = link.in_version&.then { linked_files << it unless replaced?(it) }

    private def replaced?(file) = page_path(file) && !options.part.listing?(file)
  end
end
