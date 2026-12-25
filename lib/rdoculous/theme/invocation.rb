# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Invocation < Data.define(:factory)
      def run(arguments)
        written(arguments)
      rescue RDoc::Error => error
        raise stopped_by(error)
      end

      private def look = factory.look

      private def part = factory.part

      private def written(arguments) = RDoc::RDoc.new.tap { it.document(options(arguments)) }.store

      private def stopped_by(error)
        # RDoc wraps every error raised in a page in an RDoc::Error.
        (cause = error.cause).is_a?(Error) ? Error.new("#{part.label}: #{cause.message}") : error
      end

      private def options(arguments) = part.place(parsed(arguments)).tap { render_with_look(it) }

      private def render_with_look(options)
        options.generator = factory
        # RDoc has no command-line option for this one.
        options.canonical_root = look.address
      end

      private def parsed(arguments) = RDoc::Options.new.tap { it.parse(with_look(arguments)) }

      private def with_look(arguments) = [*look.arguments(part), *arguments]
    end
  end
end
