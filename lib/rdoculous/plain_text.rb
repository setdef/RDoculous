# frozen_string_literal: true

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
