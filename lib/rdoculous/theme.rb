# frozen_string_literal: true

# RDoc's generators load through RDoc::RDoc, whose file requires each of them,
# and naming RDoc::Generator::Aliki before that file has loaded makes Ruby warn
# of a circular require.
require "rdoc/rdoc"

module RDoculous
  class Theme < RDoc::Generator::Aliki
    FOLDER = File.expand_path("theme", File.dirname(__FILE__))

    STYLESHEET = "#{FOLDER}/rdoculous.css"

    SCRIPT = "#{FOLDER}/rdoculous.js"

    PARTIALS = {
      "_header.rhtml" => ["_header.rhtml", "#{FOLDER}/_versions.rhtml", "#{FOLDER}/_user_content.rhtml"],
      "_sidebar_pages.rhtml" => ["#{FOLDER}/_sidebar_pages.rhtml", "#{FOLDER}/_sidebar_navigation.rhtml"],
    }.freeze

    CLASSLESS_PARTIALS = PARTIALS.merge("_sidebar_classes.rhtml" => Array.new).freeze

    attr_reader :switcher

    def initialize(store, options, switcher, part)
      super(store, options)
      @switcher = switcher
      @partials = store.all_classes_and_modules.empty? ? CLASSLESS_PARTIALS : PARTIALS
      @part = part
    end

    def write_style_sheet
      super
      FileUtils.cp(SCRIPT, ".", noop: dry_run)
    end

    def render(file_name) = @partials.fetch(file_name, [file_name]).map { super(it) }.join

    def contents(prefix, current) = Contents.new(pages, prefix:, current: current&.path)

    def navigation = @part.navigation

    def version_root(prefix) = prefix.join(*@part.folders.map { ".." })

    def build_search_index = super + SearchEntry.listed(text_files)

    def generate_file_files
      super
      added_pages.each { generate_page(it) }
    end

    private def added_pages = MainPageCopy.of(text_files) + indexes

    private def indexes = root_index + FolderIndex.of(pages, base: @part.folders)

    private def root_index = store.options.main_page ? [] : @part.root_index(pages)

    private def pages = @pages ||= Folder.root(text_pages.reject(&:main?))

    private def text_pages = text_files.map { Page.of(it) }

    private def text_files = files.select(&:text?)
  end
end
