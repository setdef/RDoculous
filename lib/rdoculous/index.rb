# frozen_string_literal: true

module RDoculous
  class Index
    TEMPLATE = Template.read("index.html.erb")

    ALIKI_STYLE_SHEET = "css/rdoc.css"

    def self.of(look) = new(name: look.name, switcher: look.switcher, style_sheets: look.style_sheets)

    def initialize(name:, switcher:, style_sheets:)
      @name = name
      @switcher = switcher
      @style_sheets = style_sheets
    end

    def write(site) = File.write(File.join(site, "index.html"), TEMPLATE.result_with_hash(name: @name, versions:, style_sheets:))

    private def versions = @switcher.versions.map { Entry.of(it, latest: @switcher.latest) }

    private def style_sheets = names.map { File.join(folder, it) }

    private def names = [ALIKI_STYLE_SHEET, *[Theme::STYLESHEET, *@style_sheets].map { File.basename(it) }]

    private def folder = @switcher.latest.folder
  end
end
