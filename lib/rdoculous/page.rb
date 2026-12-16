# frozen_string_literal: true

require "cgi/escape"
require "erb"
require "selma"

module RDoculous
  class Page < Data.define(:path, :title, :file)
    MAIN = "index.html"

    # selma's default sanitizer allows no element, so the rewriter keeps only
    # the text a browser shows.
    TEXT = Selma::Rewriter.new

    def self.of(file) = new(path: file.http_url, title: title(file), file: file.full_name)

    def self.title(file) = PageText.of(file).title || ERB::Util.h(file.page_name)

    # RDoc gives the main page's file the path index.html, but the sidebar
    # lists the file at its own page, so it compares that one.
    def self.located(current) = current.path.then { (it == MAIN) ? current.http_url : it }

    def self.plain(html) = CGI.unescapeHTML(TEXT.rewrite(html))

    def plain_title = Page.plain(title)

    def anchor_text(calls) = calls.apply(AnchorText.at(file, plain_title)).html(title)

    def named = AnchorText.at(file, File.basename(file))

    def folders = file.split("/")[0...-1].to_a

    def folder_at(depth) = folders[depth]
  end
end
