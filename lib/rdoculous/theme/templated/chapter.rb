# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Chapter < Data.define(:klass, :section, :constants, :attributes)
        def self.all(klass) = klass.each_section.map { |section, constants, attributes| new(klass, section, constants, attributes) }

        def groups = [*listings, *method_groups].reject(&:empty?)

        def listed? = [section.title, *groups].any?

        private def listings = [Group.new(aref, Constant, constants), Group.new(aref, Attribute, attributes)]

        private def method_groups = klass.methods_by_type(section).flat_map { |type, visibilities| typed(type, visibilities) }

        private def typed(type, visibilities) = visibilities.map { |visibility, routines| MethodGroup.new(aref, type, visibility, routines) }

        private def aref = section.aref
      end
    end
  end
end
