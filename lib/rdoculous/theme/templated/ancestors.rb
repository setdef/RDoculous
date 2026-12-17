# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Ancestors < Data.define(:klass)
        def to_a
          # RDoc's list of ancestors follows the order in which Ruby looks a
          # method up, so it is never sorted or guessed: the class, the
          # modules it includes with the latest first, then each superclass
          # and its modules. RDoc lists a module or superclass it hasn't read,
          # such as Comparable, as a String, which shows by its name; the
          # first superclass it hasn't read, such as Object, ends the list. A
          # module that a class and one of its superclasses both include
          # shows twice, as in RDoc's list (RDoc 8.1.0's
          # RDoc::NormalClass#ancestors), where Ruby lists it once: with
          # `include M` in A and in `class B < A`, B.ancestors starts
          # [B, A, M, Object] (checked 2026-12-17 on Ruby 4.1.0-preview2,
          # macOS).
          [own, *klass.ancestors.map { Ancestor.of(it, relation(it)) }]
        end

        private def own = Ancestor.new(klass.full_name, nil, "this #{klass.type}")

        private def relation(ancestor) = superclass?(ancestor) ? "superclass" : "included"

        private def superclass?(ancestor) = !klass.module? && klass.super_classes.include?(ancestor)
      end
    end
  end
end
