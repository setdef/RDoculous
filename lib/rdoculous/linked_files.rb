# frozen_string_literal: true

module RDoculous
  module LinkedFiles
    def linked_files = @linked_files ||= Set.new
  end
end

RDoc::Store.prepend(RDoculous::LinkedFiles)
