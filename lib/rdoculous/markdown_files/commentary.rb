# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Commentary < Data.define(:object, :links, :missing)
      def initialize(object:, links:, missing: []) = super

      def blocks = comment ? of(object.parse(comment)) : missing

      def of(document) = links.prose.blocks([document]).tap { Headings.new(blocks: it).top }

      private def comment = object.comment
    end
  end
end
