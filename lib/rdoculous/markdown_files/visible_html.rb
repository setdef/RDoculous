# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class VisibleHtml
      # Text that shows unless an element is open that hides what it holds. The
      # sanitizer knows which elements do, so no list here can differ from its.
      TEXT = "x"

      # The end tags that show unless the sanitizer took out their elements'
      # start tags, each in a piece before.
      ENDS = %w[</video>].freeze

      def initialize(sanitizer, **context)
        @sanitizer = sanitizer
        @context = context
        @open = ""
      end

      def hides? = !@open.empty? && swallows?(@open, TEXT)

      def read(html)
        before = @open
        text = "#{before}#{html}"
        @open = unfinished?(text) ? text : ""
        clean(text).delete_prefix(clean(before))
      end

      private def unfinished?(text) = [TEXT, *ENDS].any? { swallows?(text, it) }

      private def swallows?(text, probe) = clean("#{text}#{probe}") == clean(text)

      private def clean(html) = @sanitizer.clean(html, **@context)
    end
  end
end
