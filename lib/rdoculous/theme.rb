# frozen_string_literal: true

# RDoc's generators load through RDoc::RDoc, whose file requires each of them,
# and naming RDoc::Generator::Aliki before that file has loaded makes Ruby warn
# of a circular require.
require "rdoc/rdoc"

module RDoculous
  class Theme < RDoc::Generator::Aliki
    FOLDER = File.expand_path("theme", File.dirname(__FILE__))

    STYLESHEET = "#{FOLDER}/rdoculous.css"

    PARTIALS = {
      "_header.rhtml" => ["_header.rhtml", "#{FOLDER}/_versions.rhtml"],
      "_sidebar_pages.rhtml" => ["#{FOLDER}/_sidebar_pages.rhtml"],
    }.freeze

    attr_reader :switcher

    def initialize(store, options, switcher)
      super(store, options)
      @switcher = switcher
    end

    def render(file_name) = PARTIALS.fetch(file_name, [file_name]).map { super(it) }.join

    def contents(prefix, current) = Contents.new(pages, prefix:, current: current&.path)

    def build_search_index = super + SearchEntry.examples(text_files)

    def generate_file_files
      super
      added_pages.each { generate_page(it) }
    end

    private def added_pages = [*MainPageCopy.of(text_files), *FolderIndex.of(pages)]

    private def pages = @pages ||= Folder.root(text_pages.reject(&:main?))

    private def text_pages = text_files.map { Page.of(it) }

    private def text_files = files.select(&:text?)
  end
end
