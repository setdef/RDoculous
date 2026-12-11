# frozen_string_literal: true

module RDoculous
  class MarkdownImage
    module Reading
      def init_regexp_handlings
        super
        @markup.add_regexp_handling(BRACED, :braced_image)
      end

      def handle_regexp_braced_image(link) = handle_regexp_RDOCLINK(MarkdownImage.unbrace(link))
    end
  end
end

RDoc::Markup::ToHtml.prepend(RDoculous::MarkdownImage::Reading)
