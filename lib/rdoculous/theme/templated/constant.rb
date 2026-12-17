# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Constant < Member
        def self.title = "Constants"

        def self.listed_sigil = "::"

        def id = code_object.name

        private def sigil = "::"
      end
    end
  end
end
