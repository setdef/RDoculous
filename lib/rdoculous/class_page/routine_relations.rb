# frozen_string_literal: true

module RDoculous
  module ClassPage
    class RoutineRelations < Data.define(:method)
      def of_text = Relation.full("Calls the superclass's method", (method.superclass_method if method.calls_super))

      def of_name = [aliases, original]

      private def aliases = Relation.short("Also aliased as", *method.aliases)

      private def original = Relation.short("Alias for", method.is_alias_for)
    end
  end
end
