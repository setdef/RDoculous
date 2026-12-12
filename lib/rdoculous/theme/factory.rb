# frozen_string_literal: true

module RDoculous
  class Theme
    class Factory < Data.define(:look, :part, :github_markdown)
      def new(store, options) = Theme.new(store, options, look.switcher, part)

      def run(arguments) = RDoc::RDoc.new.tap { it.document(options(arguments)) }.store

      private def options(arguments) = placed(arguments).tap { configure(it) }

      private def configure(options)
        options.generator = self
        options.render_markdown_with(github_markdown)
      end

      private def placed(arguments) = part.place(parsed(arguments))

      private def parsed(arguments) = RDoc::Options.new.tap { it.parse(with_look(arguments)) }

      private def with_look(arguments) = [*look.arguments(part), *arguments]
    end
  end
end
