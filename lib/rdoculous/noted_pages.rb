# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module NotedPages
    def page_notes = @page_notes ||= PageNotes.new(options.part.surroundings)
  end
end
