# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Member < Data.define(:code_object)
        def self.all(code_objects) = code_objects.map { new(it) }

        def code = "#{sigil}#{code_object.name}"

        def id = code_object.aref

        private def sigil = code_object.singleton ? "::" : "#"
      end
    end
  end
end
