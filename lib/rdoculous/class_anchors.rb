# frozen_string_literal: true

module RDoculous
  class ClassAnchors < Data.define(:klass)
    def to_a = [klass.aref, klass.legacy_aref, *sections.flat_map(&:to_a)]

    private def sections = klass.each_section.map { |section, constants, attributes| SectionAnchors.new(section:, constants:, attributes:, methods: klass.methods_by_type(section)) }
  end
end
