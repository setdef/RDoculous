# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Enclosure
      # The sanitizer escapes each < and > in text, and in an attribute unless an
      # earlier one of the tag has its name, so a > ends the tag where it does in
      # a browser: outside a quoted value, which an = after a name starts.
      REST = %r{(?:[\s/]|[^\s/>](?:\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>"'][^\s>]*))?)*+>}

      TAG = %r{<(/?)([a-z][^\s/>]*)#{REST}}i

      KINDS = { "" => StartTag, "/" => EndTag }.freeze

      def self.around(html) = new.around(html)

      def self.tag(text, slash, name) = KINDS.fetch(slash).new(text:, element: Element.named(name))

      def initialize = @open = OpenElements.new

      def around(html) = "#{read(html)}#{@open.end_tags}"

      private def read(html) = html.gsub(TAG) { Enclosure.tag(it, $1.to_s, $2.to_s).read(@open) }
    end
  end
end
