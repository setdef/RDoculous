# frozen_string_literal: true

module RDoculous
  class Theme
    class Kumiko
      class Shelf < Data.define(:visibility, :groups)
        def self.all(groups)
          # RDoc lists the public methods first, so the shelves are in order.
          groups.group_by(&:visibility).map { |visibility, shelved| new(visibility, shelved) }
        end

        def title = visibility.to_s.capitalize

        def routines = ClassPage::Routine.all(groups.flat_map(&:code_objects))

        def empty? = groups.all?(&:empty?)
      end
    end
  end
end
