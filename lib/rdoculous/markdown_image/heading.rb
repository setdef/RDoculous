# frozen_string_literal: true

module RDoculous
  class MarkdownImage
    module Heading
      def plain_html = BRACED.match?(text) ? without_braces.plain_html : super

      private def without_braces = RDoc::Markup::Heading.new(level, MarkdownImage.unbrace(text))
    end
  end
end

RDoc::Markup::Heading.prepend(RDoculous::MarkdownImage::Heading)
