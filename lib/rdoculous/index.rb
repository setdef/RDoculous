# frozen_string_literal: true

module RDoculous
  class Index
    def self.of(look, template) = new(name: look.name, switcher: look.switcher, style_sheets: look.style.linked, template:)

    def initialize(name:, switcher:, style_sheets:, template:)
      @name = name
      @switcher = switcher
      @style_sheets = style_sheets
      @template = template
    end

    def folder = SiteFolder::ROOT

    def write(site) = File.write(File.join(site, "index.html"), @template.render(name: @name, versions:, style_sheets:))

    private def versions = @switcher.versions.map { Entry.of(it, latest: @switcher.latest) }

    private def style_sheets = @style_sheets.map { latest_folder.join(it) }

    private def latest_folder = @switcher.latest.folder
  end
end
