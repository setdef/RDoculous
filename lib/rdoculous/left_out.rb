# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LeftOut
    def left_out = @left_out ||= Set.new

    def leave_out(path, error)
      remove_file(path)
      left_out << "leaving out #{path}, which RDoc can't parse: #{ParseFailure.new(error:).reason}"
    end

    def leave_page_out(path) = left_out << "leaving out the page of #{path}, whose bytes aren't text"

    def leave_html_unread(page, reason) = left_out << "leaving the raw HTML on #{page} out of the link check, the files to copy, and the page's Markdown file, since a browser could read it in more than one way: #{reason}"
  end
end
