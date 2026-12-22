# frozen_string_literal: true

module RDoculous
  class Theme
    class Factory < Data.define(:theme, :look, :part)
      def new(store, options) = theme.new(store, for_generator(options), look, part)

      def run(arguments)
        written(arguments)
      rescue RDoc::Error => error
        raise stopped_by(error)
      end

      private def for_generator(options)
        # RDoc takes the address of an index without a main page from the
        # generator's options, and every other page's from the store's.
        options.dup.tap { it.canonical_root = look.address(Page::MAIN) }
      end

      private def written(arguments) = RDoc::RDoc.new.tap { it.document(options(arguments)) }.store

      private def stopped_by(error)
        # RDoc wraps every error raised in a page in an RDoc::Error.
        (cause = error.cause).is_a?(Error) ? Error.new("#{part.label}: #{cause.message}") : error
      end

      private def options(arguments) = part.place(parsed(arguments)).tap { render_with_look(it) }

      private def render_with_look(options)
        options.generator = self
        # RDoc has no command-line option for this one.
        options.canonical_root = look.address
      end

      private def parsed(arguments) = RDoc::Options.new.tap { it.parse(with_look(arguments)) }

      private def with_look(arguments) = [*look.arguments(part), *arguments]
    end
  end
end
