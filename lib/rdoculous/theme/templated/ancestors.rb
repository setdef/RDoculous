# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Ancestors < Data.define(:klass)
        def to_a = [own, *klass.ancestors.map { Ancestor.of(it, relation(it)) }]

        private def own = Ancestor.new(klass.full_name, nil, "this #{klass.type}")

        private def relation(ancestor) = superclass?(ancestor) ? "superclass" : "included"

        private def superclass?(ancestor) = !klass.module? && klass.super_classes.include?(ancestor)
      end
    end
  end
end
