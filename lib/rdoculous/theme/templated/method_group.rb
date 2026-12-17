# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class MethodGroup < Data.define(:aref, :type, :visibility, :code_objects)
        SIGILS = { "class" => "::", "instance" => "#" }.freeze

        def heading = "#{kind}-methods"

        def details = "#{kind}-method-details"

        def title = "#{visibility unless visibility == :public} #{type} methods".strip.capitalize

        def sigil = SIGILS.fetch(type)

        def members = Routine.all(code_objects)

        def empty? = code_objects.empty?

        private def kind = "#{visibility}-#{type}-#{aref}"
      end
    end
  end
end
