# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:label, :files, :main_page, :navigation)
    include Part

    def self.of(version, files, examples) = new(label: version.label, files: Examples.outside(files), main_page: version.main_page, navigation: ExamplesSection.shown(files, examples))

    def subtitle = nil

    def folders = []

    def class_pages = nil

    def examples? = false

    def root_index(_pages) = []
  end
end
