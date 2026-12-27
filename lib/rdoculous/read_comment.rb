# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class ReadComment < Data.define(:text, :markup)
    RDOC = "rdoc"

    def self.of(text, directives) = new(text:, markup: directives["markup"]&.first&.downcase)

    def in_file(file) = RDoc::Comment.new(text, file).tap { it.format = markup || RDOC }

    def text? = text.match?(/\S/)

    NONE = new(text: "", markup: nil)
  end
end
