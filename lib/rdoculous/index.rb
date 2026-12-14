# frozen_string_literal: true

module RDoculous
  class Index
    ALIKI_STYLE_SHEET = "css/rdoc.css"

    def self.of(look, template) = new(name: look.name, switcher: look.switcher, style_sheets: look.style_sheets, template:)

    def initialize(name:, switcher:, style_sheets:, template:)
      @name = name
      @switcher = switcher
      @style_sheets = style_sheets
      @template = template
    end

    def folder = SiteFolder::ROOT

    def write(site) = File.write(File.join(site, "index.html"), @template.render(name: @name, versions:, style_sheets:))

    private def versions = @switcher.versions.map { Entry.of(it, latest: @switcher.latest) }

    private def style_sheets = names.map { latest_folder.join(it) }

    private def names = [ALIKI_STYLE_SHEET, *[Theme::STYLESHEET, *@style_sheets].map { File.basename(it) }]

    private def latest_folder = @switcher.latest.folder
  end
end
