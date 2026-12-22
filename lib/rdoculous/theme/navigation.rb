# frozen_string_literal: true

module RDoculous
  class Theme
    class Navigation
      attr_reader :run

      def initialize(run, version)
        @run = run
        @version = version
      end

      def contents(prefix, current) = Contents.new(roots:, prefix:, current: current && FilePage.located(current))

      def clashes = MarkdownFiles::Clashes.new(run:, version: @version)

      private def roots = @roots ||= run.text.folders
    end
  end
end
