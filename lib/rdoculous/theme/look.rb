# frozen_string_literal: true

module RDoculous
  class Theme
    class Look < Data.define(:name, :switcher, :style_sheets, :examples, :sidebar)
      def self.of(project, sheets) = new(name: project.name, switcher: Switcher.of(project), style_sheets: project.style_sheets(sheets), examples: project.examples, sidebar: project.sidebar)

      def initialize(name:, switcher:, style_sheets:, examples: ExampleSettings::DEFAULT, sidebar: Sidebar::DEFAULT) = super

      def examples_section(files) = ExamplesSection.shown(sidebar.shown(files), examples)

      def sections = sidebar.sections

      def sites = sections.sites

      def documented(files) = sites.outside(Examples.outside(files))

      def elsewhere(files) = sites.elsewhere(sidebar.shown(Examples.outside(files)))

      def versions = switcher.versions

      def showing(version) = with(switcher: switcher.showing(version))

      def arguments(part) = ["--title", part.title(name), *[Theme::STYLESHEET, *style_sheets].flat_map { ["--template-stylesheets", it] }]
    end
  end
end
