# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HtmlPage
    class Srcset < Data.define(:text)
      # As a browser reads it: a comma inside a URL is a part of it, and only one
      # after a URL or its descriptors ends an image.
      IMAGE = /#{Candidate::URL}(?:,|[^,(]*(?:\([^)]*\)?[^,(]*)*)/

      def urls = text.gsub(IMAGE).map { Candidate.new(text: it).url }

      def map_urls(&) = text.gsub(IMAGE) { Candidate.new(text: it).lead(&) }
    end
  end
end
