# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Opening < Data.define(:html)
      IMAGE = %r{</?(?:br|img|picture|source)\b#{Enclosure::REST}}i

      LINKED_IMAGE = %r{<a\b#{Enclosure::REST}(?:\s|#{IMAGE})*+</a>}i

      BOX = %r{</?(?:div|p)\b#{Enclosure::REST}}i

      # No other heading starts inside a title, since the end tag of any heading
      # ends the one that is open.
      HEADING = %r{<h1\b#{Enclosure::REST}(?:(?!<h[1-6]\b).)*?</h[1-6]\b#{Enclosure::REST}}mi

      TITLE = /\A(?:\s|#{IMAGE}|#{LINKED_IMAGE}|#{BOX})*+#{HEADING}/

      def before_the_rest(inserted) = "#{title}#{inserted}#{html.delete_prefix(title)}"

      private def title = html[TITLE].to_s
    end
  end
end
