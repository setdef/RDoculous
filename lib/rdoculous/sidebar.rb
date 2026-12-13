# frozen_string_literal: true

module RDoculous
  class Sidebar < Data.define(:hidden)
    DEFAULT = new(hidden: [])

    def shows?(path) = hidden.none? { it.covers?(path) }

    def shown(files) = files.select { |path, _| shows?(path) }
  end
end
