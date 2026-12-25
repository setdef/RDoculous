# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Summary < Data.define(:paragraph, :page)
      SENTENCE = /.+?[.!?](?=\s|\z)/m

      def self.of(code_object) = new(paragraph_html(code_object), code_object.parent.path)

      private_class_method def self.paragraph_html(code_object) = RDoc::Markup::Document.new(*first_paragraph(code_object)).accept(code_object.formatter)

      private_class_method def self.first_paragraph(code_object) = code_object.parse(code_object.comment).parts.grep(RDoc::Markup::Paragraph).first(1)

      def text = prose[SENTENCE] || prose

      private def prose = plain.split.join(" ")

      private def plain = HtmlPage::Ambiguity.guard(page) { PlainText.of(paragraph) }
    end
  end
end
