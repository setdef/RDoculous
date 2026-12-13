# frozen_string_literal: true

module RDoculous
  module LinkedFiles
    def linked_files = @linked_files ||= Set.new

    def note_file(link) = link.file&.then { linked_files << it }
  end
end

RDoc::Store.prepend(RDoculous::LinkedFiles)
