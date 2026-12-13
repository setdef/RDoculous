# frozen_string_literal: true

module RDoculous
  class Sidebar < Data.define(:hidden, :unsearched, :sections)
    def initialize(hidden:, unsearched:, sections: Sections::DEFAULT) = super

    DEFAULT = new(hidden: [], unsearched: [])

    def shows?(path) = hidden.none? { it.covers?(path) }

    def finds?(path) = unsearched.none? { it.covers?(path) }

    def shown(files) = files.select { |path, _| shows?(path) }
  end
end
