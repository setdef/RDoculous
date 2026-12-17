# frozen_string_literal: true

module RDoculous
  class Index
    def self.of(look, template) = new(name: look.name, switcher: look.switcher, style: look.style, template:)

    def initialize(name:, switcher:, style:, template:)
      @name = name
      @switcher = switcher
      @style = style
      @template = template
    end

    def folder = SiteFolder::ROOT

    def write(site) = File.write(File.join(site, "index.html"), @template.render(name: @name, versions:, style_sheets:))

    private def versions = @switcher.versions.map { Entry.of(it, latest: @switcher.latest) }

    private def style_sheets = @style.linked(@switcher.latest.folder)
  end
end
