# frozen_string_literal: true

module RDoculous
  class Theme
    class Navigation
      attr_reader :run

      def self.of(store, look, part) = new(RunPages.new(store:, sidebar: look.sidebar), part)

      def initialize(run, part)
        @run = run
        @part = part
      end

      def contents(prefix, current) = Contents.new(roots:, prefix:, current: current && FilePage.located(current))

      def clashes = MarkdownFiles::Clashes.new(run:, version: @part.version)

      private def roots = @roots ||= @part.sections.folders(run.text.shown)
    end
  end
end
