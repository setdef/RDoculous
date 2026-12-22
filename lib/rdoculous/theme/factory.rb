# frozen_string_literal: true

module RDoculous
  class Theme
    class Factory < Data.define(:theme, :look, :part)
      def new(store, options) = theme.new(store, options, look, part)

      def run(arguments)
        written(arguments)
      rescue RDoc::Error => error
        raise stopped_by(error)
      end

      private def written(arguments) = RDoc::RDoc.new.tap { it.document(options(arguments)) }.store

      # RDoc wraps every fault in a page in an RDoc::Error, with the fault as
      # its cause, so only the code that runs RDoc's generation sees that an
      # RDoculous Error was raised there.
      private def stopped_by(error) = (cause = error.cause).is_a?(Error) ? Error.new("#{part.label}: #{cause.message}") : error

      private def options(arguments) = part.place(parsed(arguments)).tap { render_with_look(it) }

      # RDoc has no command-line option for canonical_root.
      private def render_with_look(options)
        options.generator = self
        options.canonical_root = look.address
      end

      private def parsed(arguments) = RDoc::Options.new.tap { it.parse(with_look(arguments)) }

      private def with_look(arguments) = [*look.arguments(part), *arguments]
    end
  end
end
