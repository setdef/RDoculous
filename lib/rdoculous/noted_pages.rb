# frozen_string_literal: true

module RDoculous
  module NotedPages
    def page_notes = @page_notes ||= PageNotes.new
  end
end

RDoc::Store.prepend(RDoculous::NotedPages)
