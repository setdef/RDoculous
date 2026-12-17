# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Group < Data.define(:aref, :kind, :code_objects)
        def heading = "#{aref}-#{title.downcase}"

        def title = kind.title

        def sigil = kind.listed_sigil

        def details = nil

        def members = kind.all(code_objects)

        def empty? = code_objects.empty?
      end
    end
  end
end
