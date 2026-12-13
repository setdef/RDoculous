# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:label, :files, :main_page, :navigation, :sections)
    include Part

    def self.of(version, files, look) = new(label: version.label, files: Examples.outside(files), main_page: version.main_page, navigation: look.examples_section(files), sections: look.sidebar.sections)

    def subtitle = nil

    def folders = []

    def class_pages = nil

    def examples? = false

    def root_index(_pages) = []
  end
end
