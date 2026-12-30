# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  class GitHubMarkdown
    class FrontMatter < Data.define(:node)
      DELIMITER = "---"

      def self.rewrite(root) = all(root).each(&:show)

      def self.all(root) = root.walk.select { it.type == :frontmatter }.map { new(node: it) }

      def show = node.replace(shown)

      private def shown = Commonmarker::Node.new(:html_block).tap { it.literal = html }

      private def html = yaml.to_s.empty? ? "" : "#{table || code}\n"

      private def table = yaml.mapping&.html

      private def code = "<pre><code>#{CGI.escapeHTML(yaml.text)}</code></pre>"

      private def yaml = Yaml.of(node.literal)
    end
  end
end
