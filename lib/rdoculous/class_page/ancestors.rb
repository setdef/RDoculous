# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Ancestors < Data.define(:klass)
      def to_a = [own, *above]

      def above
        # RDoc gives these in the order in which Ruby looks a method up.
        klass.ancestors.map { Ancestor.of(it, relation(it)) }
      end

      private def own = Ancestor.new(klass.full_name, nil, "this #{klass.type}")

      private def relation(ancestor) = superclass?(ancestor) ? "superclass" : "included"

      private def superclass?(ancestor) = !klass.module? && klass.super_classes.include?(ancestor)
    end
  end
end
