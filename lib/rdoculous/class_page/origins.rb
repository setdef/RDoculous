# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Origins < Data.define(:klass)
      def relations = [Relation.new("Ancestors", ancestors), Relation.new("Extended by", extenders), Relation.new("Defined in", files)]

      private def ancestors = Ancestors.new(klass).above

      private def extenders = klass.extends.map { Ancestor.of(it.module, nil) }

      private def files = klass.in_files.map { Relative.new(name: it.relative_name) }
    end
  end
end
