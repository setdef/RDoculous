# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Ancestor < Data.define(:name, :page, :relation)
        def self.of(ancestor, relation) = ancestor.is_a?(String) ? new(ancestor, nil, relation) : new(ancestor.full_name, (ancestor if ancestor.display?), relation)
      end
    end
  end
end
