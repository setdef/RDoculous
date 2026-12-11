# frozen_string_literal: true

module RDoculous
  class ExamplePage < Data.define(:file, :source)
    SOURCE = "Source"

    def comment = description.tap { it.document = document(it) }

    private def description = RDoc::Comment.new(leading_comment.text, file)

    private def leading_comment = LeadingComment.new(source, file.relative_name)

    private def document(comment) = RDoc::Markup::Document.new(title, *comment.parse.parts, *listing)

    private def title = RDoc::Markup::Heading.new(1, "<tt>#{file.base_name}</tt>")

    private def listing = [RDoc::Markup::Heading.new(2, SOURCE), code]

    private def code = RDoc::Markup::Verbatim.new(source).tap { it.format = :ruby }
  end
end
