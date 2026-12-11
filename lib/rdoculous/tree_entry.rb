# frozen_string_literal: true

module RDoculous
  class TreeEntry < Data.define(:mode, :id, :path)
    REGULAR_FILES = %w[100644 100755].freeze

    def self.parse(line)
      fields = line.split(/[ \t]/, 4)
      new(mode: fields.fetch(0), id: fields.fetch(2), path: fields.fetch(3))
    end

    def plain? = REGULAR_FILES.include?(mode)
  end
end
