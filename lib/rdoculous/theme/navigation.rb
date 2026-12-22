# frozen_string_literal: true

module RDoculous
  class Theme
    class Navigation
      attr_reader :run

      def self.of(store, look, part) = new(RunPages.new(store:, sidebar: look.sidebar), part.sections)

      def initialize(run, sections)
        @run = run
        @sections = sections
      end

      def contents(prefix, current) = Contents.new(roots:, prefix:, current: current && FilePage.located(current))

      private def roots = @roots ||= @sections.folders(run.text.shown)
    end
  end
end
