# frozen_string_literal: true

module RDoculous
  class Theme
    class Look < Data.define(:name, :switcher, :style, :sidebar, :folder)
      def self.of(project, sheets) = new(name: project.name, switcher: Switcher.of(project), style: project.style(sheets), sidebar: project.sidebar)

      def initialize(name:, switcher:, style: Style::DEFAULT, sidebar: Sidebar::DEFAULT, folder: SiteFolder::ROOT) = super

      def versions = switcher.versions

      def beside_versions = style.theme.beside_versions

      def showing(version, folder = version.folder) = with(switcher: switcher.showing(version), folder:)

      def factory(part) = Factory.new(style.theme, self, part)

      def brand(title) = switcher.offers_choice? ? name : title

      def arguments(part) = ["--title", part.title(name), *style.arguments]
    end
  end
end
