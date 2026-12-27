# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "commonmarker"

module RDoculous
  class GitHubMarkdown
    module EmptyItem
      def self.node
        # commonmarker 3.0.1 can't make a list's item, so this takes one from a
        # parsed list.
        Commonmarker.parse("-").first_child.first_child
      end
    end
  end
end
