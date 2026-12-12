# frozen_string_literal: true

require "rdoc"

module RDoculous
  module Anchors
    def to_anchor(text) = text.split("_", -1).map { super(it) }.join("_")
  end

  module HtmlBlocks
    TAGS = <<~TAGS.split.freeze
      address article aside base basefont blockquote body caption center col
      colgroup dd details dialog dir div dl dt fieldset figcaption figure footer
      form frame frameset h1 h2 h3 h4 h5 h6 head header hr html iframe legend li
      link main menu menuitem nav noframes ol optgroup option p param search
      section summary table tbody td tfoot th thead title tr track ul
    TAGS
    START = %r{\G {0,3}</?(?:#{TAGS.join('|')})(?=[ \t>]|/>|\n|\z)}i
    END_OF_BLOCK = /\n[ \t]*(?:\n|\z)/

    def _HtmlBlock
      return super unless START.match?(@string, pos)

      text = take_block
      @result = (RDoc::Markup::Raw.new(text) if html?)
      true
    end

    private def take_block
      start = pos
      self.pos = @string.index(END_OF_BLOCK, start) || @string.size
      @string[start...pos].to_s
    end
  end
end

RDoc::Text.singleton_class.prepend(RDoculous::Anchors)
RDoc::Markdown.prepend(RDoculous::HtmlBlocks)
require_relative "rdoculous/main_page"
require_relative "rdoculous/main_page_links"
require_relative "rdoculous/included_files"
require_relative "rdoculous/url"
require_relative "rdoculous/file_link"
require_relative "rdoculous/source_file"
require_relative "rdoculous/class_pages"
require_relative "rdoculous/placement"
require_relative "rdoculous/version_page"
# FileLinks, prepended after SourceLinks, reads each URL before SourceLinks
# sends it to a page of the reference, which is no file of the version.
require_relative "rdoculous/source_links"
require_relative "rdoculous/file_links"
# RawLinks notes each URL through FileLinks' note.
require_relative "rdoculous/raw_links"
# RootLinks, prepended last, runs first: every other module reads a URL that
# leads from the page, as a browser reads it.
require_relative "rdoculous/root_url"
require_relative "rdoculous/file_url"
require_relative "rdoculous/page_url"
require_relative "rdoculous/root_links"
require_relative "rdoculous/plain_text"
require_relative "rdoculous/markdown_image"
require_relative "rdoculous/markdown_image/writing"
require_relative "rdoculous/markdown_image/reading"
require_relative "rdoculous/markdown_image/heading"
require_relative "rdoculous/linkless_html"
require_relative "rdoculous/linkless_html/heading"
require_relative "rdoculous/github_markdown"
require_relative "rdoculous/github_markdown/allowlist"
require_relative "rdoculous/github_markdown/class_list"
require_relative "rdoculous/github_markdown/classes"
require_relative "rdoculous/github_markdown/relative_urls"
require_relative "rdoculous/github_markdown/sanitizer"
require_relative "rdoculous/github_markdown/text"
require_relative "rdoculous/github_markdown/heading"
require_relative "rdoculous/github_markdown/snippet"
require_relative "rdoculous/github_markdown/target"
require_relative "rdoculous/github_markdown/link"
require_relative "rdoculous/github_markdown/image"
require_relative "rdoculous/github_markdown/raw_html"
require_relative "rdoculous/github_markdown/file_page"
require_relative "rdoculous/github_markdown/href"
require_relative "rdoculous/github_markdown/rendering"
require_relative "rdoculous/github_markdown/document"
require_relative "rdoculous/github_markdown/parser"
require_relative "rdoculous/github_markdown/choice"
require_relative "rdoculous/linked_files"
require_relative "rdoculous/parse_failure"
require_relative "rdoculous/left_out_files"
require_relative "rdoculous/error"
require_relative "rdoculous/version"
require_relative "rdoculous/blobs"
require_relative "rdoculous/git"
require_relative "rdoculous/glob"
require_relative "rdoculous/examples"
require_relative "rdoculous/sources"
require_relative "rdoculous/ruby_line"
require_relative "rdoculous/comment_block"
require_relative "rdoculous/leading_comment"
require_relative "rdoculous/example_page"
require_relative "rdoculous/example"
require_relative "rdoculous/example/choice"
require_relative "rdoculous/unparseable_files"
require_relative "rdoculous/documented"
require_relative "rdoculous/trunk"
require_relative "rdoculous/tree_entry"
require_relative "rdoculous/tree"
require_relative "rdoculous/release"
require_relative "rdoculous/fault"
require_relative "rdoculous/setting"
require_relative "rdoculous/schema/rule"
require_relative "rdoculous/schema/unnamed"
require_relative "rdoculous/schema/count"
require_relative "rdoculous/schema/limit"
require_relative "rdoculous/schema/type"
require_relative "rdoculous/schema/property"
require_relative "rdoculous/schema/properties"
require_relative "rdoculous/schema/childless"
require_relative "rdoculous/schema/children"
require_relative "rdoculous/schema/valueless"
require_relative "rdoculous/schema/value"
require_relative "rdoculous/schema/shape"
require_relative "rdoculous/schema/node"
require_relative "rdoculous/schema"
require_relative "rdoculous/example_pattern"
require_relative "rdoculous/pattern_grouping"
require_relative "rdoculous/example_settings"
require_relative "rdoculous/settings"
require_relative "rdoculous/settings_file"
require_relative "rdoculous/project"
require_relative "rdoculous/switcher"
require_relative "rdoculous/switcher/link"
require_relative "rdoculous/template"
require_relative "rdoculous/page_text"
require_relative "rdoculous/page"
require_relative "rdoculous/folder"
require_relative "rdoculous/folder_index"
require_relative "rdoculous/main_page_copy"
require_relative "rdoculous/contents"
require_relative "rdoculous/search_entry"
require_relative "rdoculous/part"
require_relative "rdoculous/back_link"
require_relative "rdoculous/inflection"
require_relative "rdoculous/words"
require_relative "rdoculous/title_trim"
require_relative "rdoculous/example_folder"
require_relative "rdoculous/listed_example"
require_relative "rdoculous/example_group"
require_relative "rdoculous/folder_grouping"
require_relative "rdoculous/examples_section"
require_relative "rdoculous/example_viewer"
require_relative "rdoculous/docs"
require_relative "rdoculous/theme"
require_relative "rdoculous/theme/look"
require_relative "rdoculous/theme/factory"
require_relative "rdoculous/style_sheet"
require_relative "rdoculous/copy"
require_relative "rdoculous/stage"
require_relative "rdoculous/run"
require_relative "rdoculous/publication"
require_relative "rdoculous/reference"
require_relative "rdoculous/output_folder"
require_relative "rdoculous/index"
require_relative "rdoculous/html_page"
require_relative "rdoculous/html_page/tag"
require_relative "rdoculous/fragment"
require_relative "rdoculous/link"
require_relative "rdoculous/pages"
require_relative "rdoculous/site"
require_relative "rdoculous/help"
require_relative "rdoculous/request"
require_relative "rdoculous/command_line"
