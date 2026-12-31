# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HtmlPage
    class SingleUrl < Data.define(:text)
      # A browser ignores a line break or a tab in a URL, and spaces around it.
      def url = text.delete("\t\r\n").strip

      def map_urls = yield(url)
    end
  end
end
