# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"
require "selma"

module RDoculous
  module PlainText
    # selma's default sanitizer removes every tag and keeps the text that a
    # browser shows.
    REWRITER = Selma::Rewriter.new

    def self.of(html) = CGI.unescapeHTML(REWRITER.rewrite(html))
  end
end
