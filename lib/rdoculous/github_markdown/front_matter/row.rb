# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Row < Data.define(:key, :value)
        def self.of(pair) = new(key: pair.fetch(0), value: pair.fetch(1))

        def html = "<tr><th>#{Value.of(key).html}</th>#{Cell.new(node: value).html}</tr>"
      end
    end
  end
end
