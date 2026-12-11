# frozen_string_literal: true

module RDoculous
  class Theme
    class Factory < Data.define(:switcher)
      STYLESHEET = ["--template-stylesheets", Theme::STYLESHEET].freeze

      def new(store, options) = Theme.new(store, options, switcher)

      def run(arguments) = RDoc::RDoc.new.tap { it.document(options(arguments)) }.store

      private def options(arguments) = parsed(arguments).tap { it.generator = self }

      private def parsed(arguments) = RDoc::Options.new.tap { it.parse([*arguments, *STYLESHEET]) }
    end
  end
end
