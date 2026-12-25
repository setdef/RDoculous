# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class ListingPage < Data.define(:file, :source)
    SOURCE = "Source"

    def self.of(file, text, including) = file.relative_name.then { |path| new(file:, source: FileTypes::RUBY.include?(path) ? RubySource.new(text:, path:, including:) : PlainSource.new(text:, path:)) }

    def comment = description(source.leading_comment).tap { it.document = document(it) }

    private def description(leading) = RDoc::Comment.new(leading.text, file).tap { it.format = leading.markup }

    private def document(comment) = RDoc::Markup::Document.new(title, *comment.parse.parts, *listing)

    private def title = RDoc::Markup::Heading.new(1, "<tt>#{file.base_name}</tt>")

    private def listing = [RDoc::Markup::Heading.new(2, SOURCE), code]

    private def code = RDoc::Markup::Verbatim.new(source.text).tap { it.format = source.format }
  end
end
