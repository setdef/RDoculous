# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Image < Target
      def lead_from(rendering) = node.url = rendering.lead(url)
    end
  end
end
