# frozen_string_literal: true

module RDoculous
  class MarkdownImage
    module Writing
      def _Image = super.tap { @result = MarkdownImage.new(@result).to_s if it }
    end
  end
end

RDoc::Markdown.prepend(RDoculous::MarkdownImage::Writing)
