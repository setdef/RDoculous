# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      KINDS = {
        RDoc::Markup::BlankLine => Mark,
        RDoc::Markup::BlockQuote => Quotation,
        RDoc::Markup::Document => Nested,
        RDoc::Markup::Heading => Heading,
        RDoc::Markup::List => List,
        RDoc::Markup::Paragraph => Paragraph,
        RDoc::Markup::Raw => Raw,
        RDoc::Markup::Rule => Mark,
        RDoc::Markup::Table => Table,
        RDoc::Markup::Verbatim => Verbatim,
      }.freeze

      def self.of(element) = KINDS.fetch(element.class).new(element:)
    end
  end
end
