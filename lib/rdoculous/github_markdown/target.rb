# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Target < Data.define(:node, :url)
      def self.of(node) = new(node:, url: node.url)
    end
  end
end
