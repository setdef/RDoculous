# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    module Nodes
      def self.of(root, type) = root.walk.select { it.type == type }
    end
  end
end
