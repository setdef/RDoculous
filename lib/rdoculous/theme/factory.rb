# frozen_string_literal: true

module RDoculous
  class Theme
    class Factory < Data.define(:look, :part)
      def new(store, options) = Theme.new(store, options, look.switcher, part)

      def run(arguments) = RDoc::RDoc.new.tap { it.document(options(arguments)) }.store

      private def options(arguments) = part.place(parsed(arguments)).tap { it.generator = self }

      private def parsed(arguments) = RDoc::Options.new.tap { it.parse(with_look(arguments)) }

      private def with_look(arguments) = [*look.arguments(part), *arguments]
    end
  end
end
