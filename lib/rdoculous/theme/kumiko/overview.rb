# frozen_string_literal: true

module RDoculous
  class Theme
    class Kumiko
      class Overview < Data.define(:chapters)
        VISIBILITIES = %i[public protected private].freeze

        def constants = Templated::Constant.all(chapters.flat_map(&:constants))

        def attributes = Templated::Attribute.all(chapters.flat_map(&:attributes))

        def shelves(type) = VISIBILITIES.map { Shelf.new(it, groups_of(type, it)) }.reject(&:empty?)

        private def groups_of(type, visibility) = shelved.fetch([type, visibility], [])

        private def shelved = method_groups.group_by { [it.type, it.visibility] }

        private def method_groups = chapters.flat_map(&:method_groups)
      end
    end
  end
end
