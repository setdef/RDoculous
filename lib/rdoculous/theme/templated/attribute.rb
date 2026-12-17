# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Attribute < Member
        ACCESS = { "R" => "attr_reader", "W" => "attr_writer", "RW" => "attr_accessor" }.freeze

        def self.title = "Attributes"

        def self.listed_sigil = "#"

        def access = ACCESS.fetch(code_object.rw)
      end
    end
  end
end
