# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HtmlPage
    class Srcset < Data.define(:text)
      DESCRIPTOR = /\A\d+(?:\.\d+)?[wx],?\z/

      def urls = words.select(&:url?).map(&:url)

      def map_urls(&) = text.gsub(/\S+/) { Word.new(text: it).lead(&) }

      private def words = text.split.map { Word.new(text: it) }
    end
  end
end
