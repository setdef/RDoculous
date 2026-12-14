# frozen_string_literal: true

module RDoculous
  module LinkedFiles
    def linked_files = @linked_files ||= Set.new

    def note_file(link) = link.in_version&.then { linked_files << it unless page_path(it) }
  end
end
