# frozen_string_literal: true

require "cgi/escape"
require "erb"

module RDoculous
  class Page < Data.define(:path, :title, :folders)
    MAIN = "index.html"

    # RDoc escapes every < in a title's text, so a < in the title starts a tag.
    TAG = /<[^>]*>/

    def self.of(file) = new(path: file.path, title: title(file), folders: folders(file))

    def self.title(file) = heading(file)&.plain_html || ERB::Util.h(file.page_name)

    def self.heading(file) = file.parse(file.comment).table_of_contents.first

    def self.folders(file) = file.full_name.split("/")[0...-1].to_a

    def self.plain(html) = CGI.unescapeHTML(html.gsub(TAG, ""))

    def plain_title = Page.plain(title)

    def main? = path == MAIN

    def folder_at(depth) = folders[depth]
  end
end
