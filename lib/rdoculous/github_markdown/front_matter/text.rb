# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Text < Data.define(:literal)
        def html = yaml.to_s.empty? ? "" : "#{table || code}\n"

        def yaml = Yaml.new(text: body)

        private def table = yaml.mapping&.html

        private def code = "<pre><code>#{CGI.escapeHTML(body)}</code></pre>"

        private def body = lines.take_while { it.chomp != DELIMITER }.join

        private def lines = literal.lines.drop(1)
      end
    end
  end
end
