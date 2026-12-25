# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Scopes < Data.define(:node)
      CLASS = /class="([^"]*)"/

      PLUGINS = { syntax_highlighter: { theme: "" } }.freeze

      def to_s = grammar_html.gsub(CLASS) { prefixed(Regexp.last_match(1).to_s) }

      private def grammar_html = node.to_html(options: OPTIONS, plugins: PLUGINS)

      private def prefixed(words) = %(class="#{words.split.map { "hl-#{it}" }.join(' ')}")
    end
  end
end
