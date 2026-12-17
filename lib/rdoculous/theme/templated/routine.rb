# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Routine < Member
        def signatures = lines.map { Signature.of(code_object.name, it) }

        private def lines = (code_object.call_seq || plain).strip.lines

        private def plain
          name = code_object.name
          code_object.has_call_seq? ? name : "#{name}#{code_object.param_seq}"
        end
      end
    end
  end
end
