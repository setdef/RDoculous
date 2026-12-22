# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Description < Data.define(:klass)
      def html = document.accept(klass.formatter)

      def document
        # The page's title is the class's name already.
        Untitled.new(document: comment, titles:).to_document
      end

      private def comment = klass.parse(klass.comment_location)

      private def titles = [klass.full_name, klass.name]
    end
  end
end
