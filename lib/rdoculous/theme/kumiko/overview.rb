# frozen_string_literal: true

module RDoculous
  class Theme
    class Kumiko
      class Overview < Data.define(:chapters)
        def constants = ClassPage::Constant.all(chapters.flat_map(&:constants))

        def attributes = ClassPage::Attribute.all(chapters.flat_map(&:attributes))

        def shelves(type) = Shelf.all(typed(type)).reject(&:empty?)

        private def typed(type) = method_groups.select { it.type == type }

        private def method_groups = chapters.flat_map(&:method_groups)
      end
    end
  end
end
