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

    ALIKI_LICENSE = "#{FOLDER}/aliki-license.txt"

    def initialize(store, options, look, part)
      super(store, options)
      @look = look
      @partials = Partials.of(store)
      @part = part
    end

    def write_style_sheet
      super
      FileUtils.cp([SCRIPT, ALIKI_LICENSE], ".", noop: dry_run)
    end

    def render(file_name) = @partials.rendering(file_name).map { super(it) }.join

    def switcher = @look.switcher

    def contents(prefix, current) = Contents.new(listed, prefix:, current: current&.path)

    def navigation = @part.navigation

    def version_root(prefix) = prefix.join(*@part.folders.map { ".." })

    def build_search_index = super + SearchEntry.listed(text.found)

    def generate_file_files
      super
      added_pages.each { generate_page(it) }
    end

    private def added_pages = AddedPages.of(text, @part).all

    private def listed = @listed ||= @part.sections.folders(text.shown)

    private def text = TextFiles.of(files, store.options, @look.sidebar)
  end
end
