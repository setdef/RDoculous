# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Ancestors < Data.define(:klass)
        def to_a = [own, *klass.ancestors.map { Ancestor.of(it, relation(it)) }]

        private def own = Ancestor.new(klass.full_name, nil, "this #{klass.type}")

        private def relation(ancestor) = superclasses.include?(ancestor) ? "superclass" : "included"

        private def superclasses = (klass.type == "class") ? klass.super_classes : []
      end
    end
  end
end
