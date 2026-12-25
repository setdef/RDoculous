# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class CommentBlock < Data.define(:place, :path)
    def leads? = place.leads?

    def opens? = place.opens?

    def read(&) = parsed(&).then { |text, directives| ReadComment.of(text, directives) }

    private def parsed(&) = RDoc::Comment.parse(unindented, path, place.line, :ruby, &)

    private def unindented = place.text.gsub(/^[ \t]+/, "")
  end
end
