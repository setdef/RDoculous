# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class RoutineRelations < Data.define(:method)
      def of_text = Relation.full("Calls the superclass's method", method.superclass_method)

      def of_name = [aliases, original]

      private def aliases = Relation.short("Also aliased as", *method.aliases)

      private def original = Relation.short("Alias for", method.is_alias_for)
    end
  end
end
