# frozen_string_literal: true

module RDoculous
  class Index < Data.define(:look, :template)
    def self.of(look, template) = new(look:, template:)

    def folder = SiteFolder::ROOT

    def write(site) = File.write(File.join(site, "index.html"), template.render(name: look.name, versions:, style_sheets:))

    private def versions = look.versions.map { Entry.of(it, latest:) }

    private def style_sheets = look.style.linked(latest.folder)

    private def latest = look.switcher.latest
  end
end
