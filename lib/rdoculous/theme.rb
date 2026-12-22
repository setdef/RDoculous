# frozen_string_literal: true

# RDoc's generators load through RDoc::RDoc, whose file requires each of them,
# and naming RDoc::Generator::Aliki before that file has loaded makes Ruby warn
# of a circular require.
require "rdoc/rdoc"

module RDoculous
  class Theme < RDoc::Generator::Aliki
    FOLDER = File.expand_path("theme", __dir__)

    STYLESHEET = "#{FOLDER}/rdoculous.css"

    SCRIPT = "#{FOLDER}/rdoculous.js"

    ALIKI_LICENSE = "#{FOLDER}/aliki-license.txt"

    ALIKI_STYLE_SHEET = "css/rdoc.css"

    def self.style_sheets = [STYLESHEET]

    def self.linked_style_sheets(docs) = [ALIKI_STYLE_SHEET, File.basename(STYLESHEET)].map { docs.join(it) }

    def self.partials(store) = Partials.of(store)

    def self.beside_versions = []

    def initialize(store, options, look, part)
      super(store, options)
      @partials = self.class.partials(store)
      @branding = Branding.new(options:, look:)
      @addresses = Addresses.new(options:, look:)
      @part = part
    end

    def write_style_sheet
      super
      write_rdoculous_files
    end

    def render(file_name) = @partials.rendering(file_name).map { |partial| @branding.titled { super(partial) } }.join

    def generate_index = @addresses.indexing(files) { super }

    def switcher = look.switcher

    def site_root(prefix) = look.folder.root_from(prefix)

    def contents(prefix, current) = Contents.new(roots: listed, prefix:, current: current && FilePage.located(current))

    def generate_file_files
      super
      added_pages.each { generate_page(it) }
    end

    private def look = @branding.look

    private def write_rdoculous_files = FileUtils.cp([SCRIPT, ALIKI_LICENSE], ".", noop: dry_run)

    private def added_pages = AddedPages.of(text).all.map { @addresses.added(it) }

    private def listed = @listed ||= @part.sections.folders(text.shown)

    private def text = TextFiles.of(files, look.sidebar)
  end
end
