# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Note < Data.define(:element)
      # Matches a note as commonmarker writes it.
      SELECTOR = "section.footnotes > ol > li[id]"

      def screen = Place.new(element:, attribute: "id").unprefix
    end
  end
end
