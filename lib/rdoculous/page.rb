# frozen_string_literal: true

require "cgi/escape"
require "erb"

module RDoculous
  class Page < Data.define(:path, :title, :file)
    MAIN = "index.html"

    # RDoc escapes every < in a title's text, so a < in the title starts a tag.
    TAG = /<[^>]*>/

    def self.of(file) = new(path: file.path, title: title(file), file: file.full_name)

    def self.title(file) = PageText.of(file).title || ERB::Util.h(file.page_name)

    def self.plain(html) = CGI.unescapeHTML(html.gsub(TAG, ""))

    def plain_title = Page.plain(title)

    def anchor_text(calls) = calls.apply(AnchorText.at(file, plain_title)).html(title)

    def main? = path == MAIN

    def folders = file.split("/")[0...-1].to_a

    def folder_at(depth) = folders[depth]
  end
end
