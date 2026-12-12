# frozen_string_literal: true

module RDoculous
  class LinklessHtml
    module Heading
      def to_html = @linkless_html ||= LinklessHtml.new
    end
  end
end

RDoc::Markup::Heading.singleton_class.prepend(RDoculous::LinklessHtml::Heading)
