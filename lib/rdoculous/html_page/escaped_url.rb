# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  module HtmlPage
    class EscapedUrl < Data.define(:text)
      def map
        led = yield(url)
        (led == url) ? text : CGI.escapeHTML(led)
      end

      private def url = CGI.unescapeHTML(text)
    end
  end
end
