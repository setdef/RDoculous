# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Description < Data.define(:klass)
      def html = document.accept(klass.formatter)

      # A comment's leading heading with the class's full name or its last
      # name, such as "= Teapot::Kettle" or "= Kettle", repeats the page's
      # title, which the left margin shows. A page has one top heading, so a
      # reader who moves by headings with a screen reader meets the name once.
      # A link to the heading that this leaves out leads nowhere, and the link
      # check reports it.
      def document = Untitled.new(document: comment, titles:).to_document

      private def comment = klass.parse(klass.comment_location)

      private def titles = [klass.full_name, klass.name]
    end
  end
end
