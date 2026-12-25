# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LinkedFiles
    def linked_files = @linked_files ||= Set.new

    def note_file(link) = link.in_version&.then { linked_files << it unless page_path(it) }
  end
end
