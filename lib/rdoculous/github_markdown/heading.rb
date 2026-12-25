# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  class GitHubMarkdown
    class Heading < Data.define(:level, :text)
      def self.of(node) = new(level: node.header_level, text: Text.of(node))

      def html = CGI.escapeHTML(text)
    end
  end
end
