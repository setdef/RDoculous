# frozen_string_literal: true

module RDoculous
  class Index < Data.define(:look, :template)
    ACTIONS = Theme::Actions.new(file: MarkdownFiles::Counterpart.path(Page::MAIN)).at("front").freeze

    def folder = SiteFolder::ROOT

    def write(site) = File.write(File.join(site, "index.html"), template.render(name: look.name, versions:, style_sheets:, canonical_url:, markdown_actions: ACTIONS))

    private def versions = look.versions.map { Entry.of(it, latest:) }

    private def style_sheets = look.style.linked(latest.folder)

    private def latest = look.switcher.latest

    private def canonical_url = look.address(Page::MAIN)
  end
end
