# frozen_string_literal: true

module RDoculous
  class Theme
    class Look < Data.define(:name, :switcher, :style_sheets, :examples)
      def initialize(name:, switcher:, style_sheets:, examples: ExampleSettings::DEFAULT) = super

      def versions = switcher.versions

      def showing(version) = with(switcher: switcher.showing(version))

      def arguments(part) = ["--title", part.title(name), *[Theme::STYLESHEET, *style_sheets].flat_map { ["--template-stylesheets", it] }]
    end
  end
end
