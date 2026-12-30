# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  module MarkdownFiles
    class VisibleHtml
      # Only the sanitizer knows which elements hide what they hold. When it
      # drops this text from the end of some HTML, such an element is open
      # there.
      TEXT = "x"

      # The sanitizer drops this end tag only after it dropped the start tag,
      # which can be in an earlier piece.
      ENDS = %w[</video>].freeze

      def initialize(sanitizer)
        @sanitizer = sanitizer
        @open = ""
      end

      def hides? = !@open.empty? && swallows?(@open, TEXT)

      def links?(url) = clean(%(<a href="#{CGI.escapeHTML(url)}"></a>)).include?("href=")

      def read(html)
        before = @open
        text = "#{before}#{html}"
        @open = unfinished?(text) ? text : ""
        clean(text).delete_prefix(clean(before))
      end

      private def unfinished?(text) = [TEXT, *ENDS].any? { swallows?(text, it) }

      private def swallows?(text, probe) = clean("#{text}#{probe}") == clean(text)

      private def clean(html) = @sanitizer.clean(html)
    end
  end
end
