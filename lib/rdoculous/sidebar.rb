# frozen_string_literal: true

module RDoculous
  class Sidebar < Data.define(:hidden, :sections)
    def initialize(hidden:, sections: Sections::DEFAULT) = super

    DEFAULT = new(hidden: [])

    def shows?(path) = hidden.none? { it.covers?(path) }

    def shown(files) = files.select { |path, _| shows?(path) }
  end
end
