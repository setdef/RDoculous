# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module UnderTitle
    def put_under_title(html) = @under_title = html

    def accept_heading(heading)
      title = heading.level == 1 && res.empty?
      super
      res << take_under_title if title
    end

    def end_accepting = "#{take_under_title}#{super}"

    def titled(html) = GitHubMarkdown::Opening.new(html:).before_the_rest(take_under_title)

    # The next text has the HTML, and no text after that.
    private def take_under_title = @under_title.to_s.tap { @under_title = nil }
  end
end
