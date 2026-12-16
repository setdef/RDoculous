# frozen_string_literal: true

require "cgi/escape"
require "selma"

module RDoculous
  module PlainText
    # selma's default sanitizer allows no element, so the rewriter keeps only
    # the text a browser shows.
    REWRITER = Selma::Rewriter.new

    def self.of(html) = CGI.unescapeHTML(REWRITER.rewrite(html))
  end
end
